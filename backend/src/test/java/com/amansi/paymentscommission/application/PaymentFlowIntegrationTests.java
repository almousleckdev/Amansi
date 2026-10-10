package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.cartordering.application.OrderService;
import com.amansi.cartordering.application.VendorOrderService;
import com.amansi.cartordering.application.VendorResponseTimeoutService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.domain.CancelResult;
import com.amansi.paymentscommission.domain.InvalidWebhookException;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.amansi.vendormanagement.application.ResolvedVendorStaffActor;
import com.amansi.vendormanagement.application.VendorStaffActorContext;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorCompletionService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicBoolean;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doCallRealMethod;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;

@SpringBootTest
@RecordApplicationEvents
class PaymentFlowIntegrationTests extends PostgresIntegrationTest {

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
    ApplicationEvents recordedEvents;

    @Autowired
    OrderService orders;

    @Autowired
    PaymentSystemRepository system;

    @Autowired
    FakePaymentProvider provider;

    @Autowired
    VendorOrderService vendorOrders;

    @Autowired
    VendorResponseTimeoutService timeout;

    @MockitoSpyBean
    OrderPaymentService orderPaymentService;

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
        seed.hoursEveryDay(location, business, "00:00", "23:59");
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
        TenantContext.clear();
        VendorStaffActorContext.clear();
    }

    private void asVendor(UUID businessId, Runnable work) {
        TenantContext.set(TenantId.of(businessId));
        VendorStaffActorContext.set(new ResolvedVendorStaffActor(UUID.randomUUID(), VendorStaffRole.OWNER));
        try {
            work.run();
        } finally {
            VendorStaffActorContext.clear();
            TenantContext.clear();
        }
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

    private void refundWebhook(String eventId, PaymentEventType type, String reference, String refundReference) {
        webhooks.handle(FakePaymentProvider.webhook(eventId, type, reference, 6890, "XOF", refundReference),
            FakePaymentProvider.VALID_SIGNATURE);
    }

    private Payment paidThenCancelled() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_paid_" + orderId, PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));
        return system.findByProviderReferenceForUpdate(reference).orElseThrow();
    }

    private Payment reload(Payment payment) {
        return system.findById(payment.id()).orElseThrow();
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

    private void providerSaysPaid(String reference, long amount) {
        provider.providerSays(reference, new ProviderPaymentState(ProviderPaymentStateStatus.SUCCEEDED, amount, "XOF"));
    }

    @Test
    void confirmingAsksTheProviderAndPlacesTheOrderWithoutAnyWebhook() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        providerSaysPaid(reference, 6890);

        var confirmed = asCustomer(customer, () -> payments.confirm(customer, orderId));

        assertThat(confirmed.status()).isEqualTo(PaymentStatus.CAPTURED);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
        assertThat(seed.orderPaidAt(orderId)).isNotNull();
    }

    @Test
    void confirmingChangesNothingWhileTheProviderStillWaitsForTheCustomer() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        startAndGetReference(customer, orderId);

        var confirmed = asCustomer(customer, () -> payments.confirm(customer, orderId));

        assertThat(confirmed.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void confirmingRefusesAnAmountThatIsNotTheOrderTotal() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        providerSaysPaid(reference, 100);

        var confirmed = asCustomer(customer, () -> payments.confirm(customer, orderId));

        assertThat(confirmed.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void confirmingTwiceOrAfterTheWebhookPlacesTheOrderOnlyOnce() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        providerSaysPaid(reference, 6890);

        asCustomer(customer, () -> payments.confirm(customer, orderId));
        asCustomer(customer, () -> payments.confirm(customer, orderId));
        webhook("evt_late", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        verify(orderPaymentService, times(1)).markPaid(orderId);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
    }

    @Test
    void anotherCustomerCannotConfirmAnOrdersPayment() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        providerSaysPaid(reference, 6890);
        var stranger = UUID.randomUUID();

        assertThatThrownBy(() -> asCustomer(stranger, () -> payments.confirm(stranger, orderId)))
            .isInstanceOf(com.amansi.platform.api.ResourceNotFoundException.class);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void confirmingMarksAPaymentTheProviderCancelledAsFailed() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        provider.providerSays(reference, new ProviderPaymentState(ProviderPaymentStateStatus.CANCELLED, 6890, "XOF"));

        var confirmed = asCustomer(customer, () -> payments.confirm(customer, orderId));

        assertThat(confirmed.status()).isEqualTo(PaymentStatus.FAILED);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void theReconcilerSettlesAPaymentTheWebhookNeverReported() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        seed.setPaymentCreatedAt(system.findByProviderReferenceForUpdate(reference).orElseThrow().id(), NOON.minusSeconds(60));
        providerSaysPaid(reference, 6890);

        reconciler.runOnce();

        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
    }

    @Test
    void theReconcilerLeavesAFreshPaymentToTheWebhookAndTheApp() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        providerSaysPaid(reference, 6890);

        reconciler.runOnce();

        assertThat(provider.retrieveCalls()).isZero();
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void aPaymentThatSucceededAfterTheOrderExpiredIsRefundedByTheReconciler() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        seed.setPaymentCreatedAt(system.findByProviderReferenceForUpdate(reference).orElseThrow().id(), NOON.minusSeconds(60));
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));
        provider.cancelResult(CancelResult.ALREADY_SUCCEEDED);
        providerSaysPaid(reference, 6890);

        reconciler.runOnce();
        reconciler.runOnce();

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
    }

    @Test
    void onePaymentTheProviderCannotAnswerForDoesNotStopTheOthersFromBeingSettled() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        var firstOrder = pendingOrder(first);
        var secondOrder = pendingOrder(second);
        var firstReference = startAndGetReference(first, firstOrder);
        var secondReference = startAndGetReference(second, secondOrder);
        for (var reference : new String[] {firstReference, secondReference}) {
            seed.setPaymentCreatedAt(system.findByProviderReferenceForUpdate(reference).orElseThrow().id(), NOON.minusSeconds(60));
        }
        provider.failRetrievalsFor(firstReference);
        providerSaysPaid(secondReference, 6890);

        reconciler.runOnce();

        assertThat(seed.orderStatus(firstOrder)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.orderStatus(secondOrder)).isEqualTo("PLACED");
    }

    @Test
    void anOrderCannotBePaidForOnceTheRestaurantIsClosed() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        seed.setLocationStatus(location, "CLOSED");

        assertThatThrownBy(() -> asCustomer(customer, () -> payments.startPayment(customer, orderId)))
            .isInstanceOf(com.amansi.platform.api.ConflictException.class)
            .hasMessageContaining("closed");
        assertThat(provider.createCalls()).isZero();
    }

    @Test
    void anOrderCannotBePaidForOutsideOpeningHours() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "06:00", "11:00");
        var lateOrder = seed.orderWithTotal(customer, business, location, "AMS-LATE", "PENDING_PAYMENT", 6890, NOON);

        assertThatThrownBy(() -> asCustomer(customer, () -> payments.startPayment(customer, lateOrder)))
            .isInstanceOf(com.amansi.platform.api.ConflictException.class);
        assertThat(orderId).isNotNull();
    }

    @Test
    void aPaymentAlreadyStartedCannotBeRestartedAfterTheRestaurantCloses() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        asCustomer(customer, () -> payments.startPayment(customer, orderId));
        seed.setLocationStatus(location, "TEMPORARILY_UNAVAILABLE");

        assertThatThrownBy(() -> asCustomer(customer, () -> payments.startPayment(customer, orderId)))
            .isInstanceOf(com.amansi.platform.api.ConflictException.class);
    }

    @Test
    void aPaymentThatWasAlreadyTakenIsStillSettledWhenTheRestaurantClosedMeanwhile() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        seed.setLocationStatus(location, "CLOSED");
        providerSaysPaid(reference, 6890);

        var confirmed = asCustomer(customer, () -> payments.confirm(customer, orderId));

        assertThat(confirmed.status()).isEqualTo(PaymentStatus.CAPTURED);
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
        assertThat(recordedEvents.stream(PaymentRefunded.class)).singleElement()
            .satisfies(refunded -> assertThat(refunded.customerId()).isEqualTo(customer));
    }

    @Test
    void cancellingAPaidOrderRefundsIt() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));
        reconciler.runOnce();

        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void cancellingAnUnpaidOrderCancelsTheProviderPayment() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);

        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));
        reconciler.runOnce();

        assertThat(provider.cancelledReferences()).containsExactly(reference);
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.FAILED);
    }

    @Test
    void aPaymentThatAlreadySucceededAtTheProviderIsLeftForTheWebhook() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));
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
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));

        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(payment.refundReference()).isNotNull();
        refundWebhook("evt_2", PaymentEventType.REFUND_SUCCEEDED, reference, payment.refundReference());
        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(recordedEvents.stream(PaymentRefunded.class)).hasSize(1);
        refundWebhook("evt_3", PaymentEventType.REFUND_SUCCEEDED, reference, payment.refundReference());
        assertThat(recordedEvents.stream(PaymentRefunded.class)).hasSize(1);
    }

    @Test
    void aFailedRefundIsMarkedAndCanBeRetried() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        provider.failRefunds(true);
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));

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
        asCustomer(first, () -> orders.cancel(first, firstOrder, "changed my mind"));
        asCustomer(second, () -> orders.cancel(second, secondOrder, "changed my mind"));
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
        asCustomer(first, () -> orders.cancel(first, firstOrder, "changed my mind"));
        asCustomer(second, () -> orders.cancel(second, secondOrder, "changed my mind"));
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
        asCustomer(customer, () -> orders.cancel(customer, orderId, "changed my mind"));

        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
        assertThat(system.findByStatus(PaymentStatus.CAPTURED, 200)).hasSize(105);
    }

    @Test
    void aRefundCreatedAsSucceededThatLaterFailsIsMarkedFailedAndListedForAdmins() {
        var payment = paidThenCancelled();
        reconciler.runOnce();
        var refunded = reload(payment);
        assertThat(refunded.status()).isEqualTo(PaymentStatus.REFUNDED);

        refundWebhook("evt_r1", PaymentEventType.REFUND_FAILED, payment.providerReference(), refunded.refundReference());

        var failed = reload(payment);
        assertThat(failed.status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        assertThat(failed.refundedAt()).isNull();
        assertThat(seed.webhookEventOutcome("evt_r1")).isEqualTo("APPLIED");
        assertThat(system.findPageByStatus(PaymentStatus.REFUND_FAILED, PageRequest.of(0, 20, 100)).items())
            .extracting(Payment::id).containsExactly(payment.id());
    }

    @Test
    void aTimedOutRefundThatSucceededAtTheProviderEndsRefunded() {
        var payment = paidThenCancelled();
        provider.failRefundsFor("refund-" + payment.id());
        reconciler.runOnce();
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUND_FAILED);

        refundWebhook("evt_r1", PaymentEventType.REFUND_SUCCEEDED, payment.providerReference(), "re_late");

        var refunded = reload(payment);
        assertThat(refunded.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(refunded.refundReference()).isEqualTo("re_late");
    }

    @Test
    void anEventForAnotherRefundOfTheSamePaymentIsIgnored() {
        var payment = paidThenCancelled();
        provider.refundsSucceedImmediately(false);
        reconciler.runOnce();
        var pending = reload(payment);

        refundWebhook("evt_r1", PaymentEventType.REFUND_SUCCEEDED, payment.providerReference(), "re_other");
        refundWebhook("evt_r2", PaymentEventType.REFUND_FAILED, payment.providerReference(), "re_other");

        var unchanged = reload(payment);
        assertThat(unchanged.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(unchanged.refundReference()).isEqualTo(pending.refundReference());
        assertThat(seed.webhookEventOutcome("evt_r1")).isEqualTo("IGNORED");
        assertThat(seed.webhookEventOutcome("evt_r2")).isEqualTo("IGNORED");
    }

    @Test
    void aRefundSuccessThatArrivesBeforeTheRefundIsRecordedStillKeepsTheReference() {
        var payment = paidThenCancelled();
        provider.refundsSucceedImmediately(false);
        provider.onRefundCreated(refund -> refundWebhook(
            "evt_fast", PaymentEventType.REFUND_SUCCEEDED, payment.providerReference(), refund.reference()));

        reconciler.runOnce();

        var refunded = reload(payment);
        assertThat(refunded.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(refunded.refundReference()).isEqualTo(provider.refundReferenceFor("refund-" + payment.id()));
        assertThat(seed.webhookEventOutcome("evt_fast")).isEqualTo("APPLIED");
    }

    @Test
    void retryingARefundTheProviderFailedIssuesANewRefundWithANewKey() {
        var payment = paidThenCancelled();
        provider.refundsSucceedImmediately(false);
        reconciler.runOnce();
        var firstRefund = reload(payment).refundReference();
        refundWebhook("evt_r1", PaymentEventType.REFUND_FAILED, payment.providerReference(), firstRefund);
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        provider.refundsSucceedImmediately(true);

        assertThat(refunds.retryFailedRefund(payment.id())).isEqualTo(RefundStart.STARTED);

        var refunded = reload(payment);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id(), "refund-" + payment.id() + "-1");
        assertThat(refunded.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(refunded.refundAttempt()).isEqualTo(1);
        assertThat(refunded.refundReference())
            .isEqualTo(provider.refundReferenceFor("refund-" + payment.id() + "-1"))
            .isNotEqualTo(firstRefund);
    }

    @Test
    void retryingAfterATimeoutReusesTheSameKey() {
        var payment = paidThenCancelled();
        provider.failRefunds(true);
        reconciler.runOnce();
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        provider.failRefunds(false);

        refunds.retryFailedRefund(payment.id());

        assertThat(provider.attemptedRefundKeys()).containsExactly("refund-" + payment.id(), "refund-" + payment.id());
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(seed.paymentRefundAttempt(payment.id())).isZero();
    }

    @Test
    void aTimedOutRefundLaterConfirmedFailedIsRetriedWithANewKey() {
        var payment = paidThenCancelled();
        provider.failRefunds(true);
        reconciler.runOnce();
        provider.failRefunds(false);
        refundWebhook("evt_r1", PaymentEventType.REFUND_FAILED, payment.providerReference(), "re_timed_out");
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUND_FAILED);
        assertThat(reload(payment).refundReference()).isEqualTo("re_timed_out");

        refunds.retryFailedRefund(payment.id());

        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id() + "-1");
        assertThat(reload(payment).status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void aStuckRefundIsClaimedByExactlyOneOfSeveralParallelCalls() throws Exception {
        var customer = UUID.randomUUID();
        var orderId = seed.orderWithTotal(customer, business, location, "AMS-STUCK001", "CANCELLED", 6890, NOON);
        var paymentId = seed.payment(orderId, customer, business, "REFUND_PENDING", "pi_stuck");
        seed.setPaymentUpdatedAt(paymentId, NOON.minusSeconds(300));
        var entered = new CountDownLatch(1);
        var release = new CountDownLatch(1);
        var first = new AtomicBoolean(true);
        provider.onRefundCreated(refund -> {
            if (first.getAndSet(false)) {
                entered.countDown();
                awaitQuietly(release);
            }
        });
        var pool = Executors.newFixedThreadPool(4);
        var completion = new ExecutorCompletionService<Void>(pool);
        var start = new CountDownLatch(1);
        for (int i = 0; i < 4; i++) {
            completion.submit(() -> {
                start.await();
                refunds.refund(paymentId);
                return null;
            });
        }
        start.countDown();

        assertThat(entered.await(30, TimeUnit.SECONDS)).isTrue();
        for (int i = 0; i < 3; i++) {
            assertThat(completion.poll(30, TimeUnit.SECONDS)).isNotNull().succeedsWithin(1, TimeUnit.SECONDS);
        }
        release.countDown();
        assertThat(completion.poll(30, TimeUnit.SECONDS)).isNotNull().succeedsWithin(1, TimeUnit.SECONDS);
        pool.shutdown();

        assertThat(provider.attemptedRefundKeys()).containsExactly("refund-" + paymentId);
        assertThat(system.findById(paymentId).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void aFailureWhilePlacingTheOrderRollsTheWholeWebhookBack() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        doThrow(new IllegalStateException("order store unavailable")).doCallRealMethod()
            .when(orderPaymentService).markPaid(any());

        assertThatThrownBy(() -> webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890))
            .isInstanceOf(IllegalStateException.class);

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(seed.webhookEventCount()).isZero();
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");

        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
        assertThat(seed.webhookEventOutcome("evt_1")).isEqualTo("APPLIED");
    }

    @Test
    void aRejectedPaidOrderIsRefundedOnceInFull() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asVendor(business, () -> vendorOrders.reject(orderId, "closed early"));

        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(seed.orderStatus(orderId)).isEqualTo("REJECTED");
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void aVendorCancelledAcceptedOrderIsRefunded() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        asVendor(business, () -> vendorOrders.accept(orderId, 15));
        asVendor(business, () -> vendorOrders.cancel(orderId, "out of rice"));

        reconciler.runOnce();

        assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.REFUNDED);
    }

    @Test
    void anUnansweredPaidOrderIsCancelledByTheTimeoutAndRefunded() {
        var customer = UUID.randomUUID();
        var orderId = pendingOrder(customer);
        var reference = startAndGetReference(customer, orderId);
        webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
        seed.markOrderPaid(orderId, NOON.minus(Duration.ofMinutes(16)));

        var cancelled = timeout.cancelUnanswered();
        reconciler.runOnce();
        reconciler.runOnce();

        var payment = system.findByProviderReferenceForUpdate(reference).orElseThrow();
        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(orderId)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(orderId)).isEqualTo("VENDOR_NO_RESPONSE");
        assertThat(payment.status()).isEqualTo(PaymentStatus.REFUNDED);
        assertThat(provider.refundKeys()).containsExactly("refund-" + payment.id());
    }

    @Test
    void activeVendorStatesAreNeverRefunded() {
        for (var status : List.of("ACCEPTED", "PREPARING", "READY_FOR_PICKUP")) {
            var customer = UUID.randomUUID();
            var orderId = pendingOrder(customer);
            var reference = startAndGetReference(customer, orderId);
            webhook("evt_" + status, PaymentEventType.PAYMENT_SUCCEEDED, reference, 6890);
            seed.setOrderStatus(orderId, status);

            reconciler.runOnce();

            assertThat(system.findByProviderReferenceForUpdate(reference).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
        }
        assertThat(provider.refundKeys()).isEmpty();
    }

    private static void awaitQuietly(CountDownLatch latch) {
        try {
            latch.await(30, TimeUnit.SECONDS);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }
}
