package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class PaymentFlowIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @TestConfiguration
    static class FakeProviderAtNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }

        @Bean
        @Primary
        FakePaymentProvider fakePaymentProvider() {
            return new FakePaymentProvider();
        }
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    PaymentService payments;

    @Autowired
    WebhookService webhooks;

    @Autowired
    PaymentReconciler reconciler;

    @Autowired
    RefundService refunds;

    @Autowired
    OrderService orders;

    @Autowired
    PaymentSystemRepository system;

    @Autowired
    FakePaymentProvider provider;

    private final AtomicInteger counter = new AtomicInteger();

    StorefrontSeed seed;
    UUID business;
    UUID location;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        provider.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> action) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return action.get();
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private UUID pendingOrder(UUID customer) {
        return seed.orderWithTotal(customer, business, location, "AMS-" + counter.incrementAndGet(), "PENDING_PAYMENT", 6890, NOON);
    }

    private String startAndGetReference(UUID customer, UUID orderId) {
        asCustomer(customer, () -> payments.startPayment(customer, orderId));
        return system.findByStatus(PaymentStatus.PENDING, 10).stream()
            .filter(p -> p.orderId().equals(orderId)).findFirst().orElseThrow().providerReference();
    }

    private void webhook(String eventId, PaymentEventType type, String reference, long amount) {
        webhooks.handle(FakePaymentProvider.webhook(eventId, type, reference, amount, "XOF"), FakePaymentProvider.VALID_SIGNATURE);
    }

    @Test
    void startingAPaymentCreatesItForTheOrderTotalAndReturnsTheClientSecret() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);

        var started = asCustomer(customer, () -> payments.startPayment(customer, orderId));

        assertThat(started.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(started.amount()).isEqualTo(Money.of(6890, CurrencyCode.XOF));
        assertThat(started.clientSecret()).startsWith("secret_pi_fake_");
        assertThat(system.findByStatus(PaymentStatus.PENDING, 10)).hasSize(1);
    }

    @Test
    void startingTwiceReturnsTheSamePaymentAndSecretWithoutASecondProviderPayment() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);

        var first = asCustomer(customer, () -> payments.startPayment(customer, orderId));
        var second = asCustomer(customer, () -> payments.startPayment(customer, orderId));

        assertThat(second.paymentId()).isEqualTo(first.paymentId());
        assertThat(second.clientSecret()).isEqualTo(first.clientSecret());
        assertThat(provider.createCalls()).isEqualTo(1);
    }

    @Test
    void parallelStartsCreateExactlyOnePayment() throws Exception {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var pool = Executors.newFixedThreadPool(8);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<UUID>>();
        for (int i = 0; i < 8; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                return asCustomer(customer, () -> payments.startPayment(customer, orderId)).paymentId();
            }));
        }
        start.countDown();

        var ids = new HashSet<UUID>();
        for (var future : futures) {
            ids.add(future.get(60, TimeUnit.SECONDS));
        }
        pool.shutdown();

        assertThat(ids).hasSize(1);
        assertThat(system.findByStatus(PaymentStatus.PENDING, 10)).hasSize(1);
    }

    @Test
    void aForeignMissingOrNonPayableOrderCannotBePaid() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var orderId = pendingOrder(owner);
        var placed = seed.orderWithTotal(owner, business, location, "AMS-PLACED01", "PLACED", 6890, NOON);

        assertThatThrownBy(() -> asCustomer(stranger, () -> payments.startPayment(stranger, orderId)))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> asCustomer(owner, () -> payments.startPayment(owner, UUID.randomUUID())))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> asCustomer(owner, () -> payments.startPayment(owner, placed)))
            .isInstanceOf(ConflictException.class);
        assertThat(system.findByStatus(PaymentStatus.PENDING, 10)).isEmpty();
    }

    @Test
    void aProviderOutageWhileStartingCreatesNothing() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        provider.failCreates(true);

        assertThatThrownBy(() -> asCustomer(customer, () -> payments.startPayment(customer, orderId)))
            .isInstanceOf(ProviderUnavailableException.class);
        assertThat(system.findByStatus(PaymentStatus.PENDING, 10)).isEmpty();
    }

    @Test
    void aVerifiedSuccessCapturesThePaymentAndPlacesTheOrder() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
        assertThat(seed.webhookEventOutcome("evt_1")).isEqualTo("APPLIED");
    }

    @Test
    void aBadSignatureChangesNothing() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        assertThatThrownBy(() -> webhooks.handle(
            FakePaymentProvider.webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890, "XOF"), "forged"))
            .isInstanceOf(InvalidWebhookException.class);

        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.webhookEventCount()).isZero();
    }

    @Test
    void aMismatchedAmountOrCurrencyIsRejectedAndChangesNothing() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 1);
        webhooks.handle(FakePaymentProvider.webhook("evt_2", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890, "EUR"),
            FakePaymentProvider.VALID_SIGNATURE);

        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(seed.webhookEventOutcome("evt_1")).isEqualTo("REJECTED");
        assertThat(seed.webhookEventOutcome("evt_2")).isEqualTo("REJECTED");
    }

    @Test
    void aDuplicateWebhookIsAppliedOnce() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        assertThat(seed.webhookEventCount()).isEqualTo(1);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
    }

    @Test
    void parallelDuplicateWebhooksCaptureOnce() throws Exception {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        var pool = Executors.newFixedThreadPool(8);
        var start = new CountDownLatch(1);
        var futures = new ArrayList<Future<?>>();
        for (int i = 0; i < 8; i++) {
            futures.add(pool.submit(() -> {
                start.await();
                webhook("evt_same", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
                return null;
            }));
        }
        start.countDown();
        for (var future : futures) {
            future.get(60, TimeUnit.SECONDS);
        }
        pool.shutdown();

        assertThat(seed.webhookEventCount()).isEqualTo(1);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
    }

    @Test
    void anUnknownReferenceIsAcknowledgedAndIgnored() {
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, "pi_unknown", 6890);

        assertThat(seed.webhookEventOutcome("evt_1")).isEqualTo("IGNORED");
    }

    @Test
    void aPaymentThatArrivesAfterTheOrderWasCancelledIsRefundedOnceInFull() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        seed.setOrderStatus(orderId, "CANCELLED");

        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void cancellingAPaidOrderRefundsIt() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        asCustomer(customer, () -> orders.cancel(customer, orderId));
        reconciler.runOnce();

        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void cancellingAnUnpaidOrderCancelsTheProviderPayment() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        asCustomer(customer, () -> orders.cancel(customer, orderId));
        reconciler.runOnce();

        assertThat(provider.cancelledReferences()).containsExactly(reference);
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.FAILED);
    }

    @Test
    void aPaymentThatAlreadySucceededAtTheProviderIsLeftForTheWebhook() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        asCustomer(customer, () -> orders.cancel(customer, orderId));
        provider.cancelResult(CancelResult.ALREADY_SUCCEEDED);

        reconciler.runOnce();

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.PENDING);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        reconciler.runOnce();
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void aPaidOrderThatIsNotCancelledIsNeverRefunded() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        reconciler.runOnce();

        assertThat(provider.refundKeys()).isEmpty();
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
    }

    @Test
    void aRefundThatIsNotConfirmedYetWaitsForTheRefundWebhook() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        provider.refundsSucceedImmediately(false);
        asCustomer(customer, () -> orders.cancel(customer, orderId));

        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(payment.refundReference()).isNotNull();
        webhook("evt_2", PaymentEventType.REFUND_SUCCEEDED, reference, 6890);
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void aFailedRefundIsMarkedAndCanBeRetried() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        provider.failRefunds(true);
        asCustomer(customer, () -> orders.cancel(customer, orderId));

        reconciler.runOnce();

        var failed = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(failed.status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        provider.failRefunds(false);
        refunds.refund(failed.id());
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void aRefundStuckWithoutAReferenceIsRetriedByTheReconciler() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        seed.setPaymentStatus(payment.id(), "REFUND_PENDING");
        seed.setPaymentUpdatedAt(payment.id(), NOON.minusSeconds(300));

        reconciler.runOnce();

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void oneCrashingRefundDoesNotStopTheReconcilerFromRefundingTheOthers() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        var firstOrder = pendingOrder(first);
        var secondOrder = pendingOrder(second);
        var firstRef = startAndGetReference(first, firstOrder);
        var secondRef = startAndGetReference(second, secondOrder);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, firstRef, 6890);
        webhook("evt_2", PaymentEventType.PAYMENT_SUCCEEDED, secondRef, 6890);
        asCustomer(first, () -> orders.cancel(first, firstOrder));
        asCustomer(second, () -> orders.cancel(second, secondOrder));
        var captured = system.findByStatus(PaymentStatus.CAPTURED, 10);
        var crashing = captured.getFirst();
        var other = captured.getLast();
        provider.crashRefundsFor("refund-" + crashing.id());

        assertThatCode(() -> reconciler.runOnce()).doesNotThrowAnyException();

        assertThat(system.findByIdForUpdate(other.id()).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(system.findByIdForUpdate(crashing.id()).orElseThrow().status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(provider.refundKeys()).containsExactly("refund-" + other.id());
    }

    @Test
    void oneCrashingCancellationDoesNotStopTheReconcilerFromCancellingTheOthers() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        var firstOrder = pendingOrder(first);
        var secondOrder = pendingOrder(second);
        startAndGetReference(first, firstOrder);
        startAndGetReference(second, secondOrder);
        asCustomer(first, () -> orders.cancel(first, firstOrder));
        asCustomer(second, () -> orders.cancel(second, secondOrder));
        var pending = system.findByStatus(PaymentStatus.PENDING, 10);
        var crashing = pending.getFirst();
        var other = pending.getLast();
        provider.crashCancelsFor(crashing.providerReference());

        assertThatCode(() -> reconciler.runOnce()).doesNotThrowAnyException();

        assertThat(system.findByIdForUpdate(other.id()).orElseThrow().status()).isEqualTo(PaymentStatus.FAILED);
        assertThat(system.findByIdForUpdate(crashing.id()).orElseThrow().status()).isEqualTo(PaymentStatus.PENDING);
    }

    @Test
    void aCancelledOrderBehindMoreThanAPageOfPaidOrdersIsStillRefundedOnce() {
        for (int i = 0; i < 105; i++) {
            var customer = UUID.randomUUID();
            var paidOrder = seed.orderWithTotal(customer, business, location, "AMS-PAID" + i, "PLACED", 6890, NOON);
            var paid = seed.payment(paidOrder, customer, business, "CAPTURED", "pi_paid_" + i);
            seed.setPaymentCreatedAt(paid, NOON.minusSeconds(3600 - i));
        }
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asCustomer(customer, () -> orders.cancel(customer, orderId));

        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
        assertThat(system.findByStatus(PaymentStatus.CAPTURED, 200)).hasSize(105);
    }
}
