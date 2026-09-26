package com.amansi.paymentscommission.infrastructure;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.paymentscommission.domain.Payment;
import com.amansi.paymentscommission.domain.PaymentRepository;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.paymentscommission.domain.WebhookEventRepository;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.CustomerScopedRunner;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataAccessException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
@Import(CustomerScopedRunner.class)
class PaymentRepositoryIntegrationTests {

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
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    PaymentRepository repository;

    @Autowired
    PaymentSystemRepository system;

    @Autowired
    WebhookEventRepository events;

    @Autowired
    CustomerScopedRunner runner;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    PlatformTransactionManager transactionManager;

    @Autowired
    TenantScopedTransactionAspect tenantAspect;

    StorefrontSeed seed;
    UUID businessA;
    UUID businessB;

    @BeforeEach
    void seedBusinesses() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
    }

    @AfterEach
    void clearContexts() {
        AuthenticatedActorContext.clear();
        TenantContext.clear();
    }

    private <T> T asCustomer(UUID customer, Supplier<T> work) {
        AuthenticatedActorContext.set(new AuthenticatedToken(customer, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        try {
            return runner.run(work);
        } finally {
            AuthenticatedActorContext.clear();
        }
    }

    private long countAsPlainApp(String table) {
        return new TransactionTemplate(transactionManager).execute(status ->
            jdbc.queryForObject("select count(*) from " + table, Long.class));
    }

    @Test
    void aSavedPaymentRoundTripsThroughTheCustomerPath() {
        var customer = UUID.randomUUID();
        var payment = Payment.create(UUID.randomUUID(), customer, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);

        var inserted = asCustomer(customer, () -> repository.insert(payment));
        var loaded = asCustomer(customer, () -> repository.findByOrderIdAndCustomerId(payment.orderId(), customer)).orElseThrow();

        assertThat(inserted).isTrue();
        assertThat(loaded.id()).isEqualTo(payment.id());
        assertThat(loaded.amount()).isEqualTo(Money.of(6890, CurrencyCode.XOF));
        assertThat(loaded.status()).isEqualTo(PaymentStatus.PENDING);
        assertThat(loaded.providerReference()).isEqualTo("pi_1");
        assertThat(loaded.businessId()).isEqualTo(businessA);
        assertThat(loaded.createdAt()).isEqualTo(NOON);
    }

    @Test
    void aSecondPaymentForTheSameOrderIsRefusedWithoutAnError() {
        var customer = UUID.randomUUID();
        var order = UUID.randomUUID();
        var first = Payment.create(order, customer, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);
        var second = Payment.create(order, customer, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_2", NOON);

        assertThat(asCustomer(customer, () -> repository.insert(first))).isTrue();
        assertThat(asCustomer(customer, () -> repository.insert(second))).isFalse();
        assertThat(asCustomer(customer, () -> repository.findByOrderIdAndCustomerId(order, customer)).orElseThrow().providerReference())
            .isEqualTo("pi_1");
    }

    @Test
    void aPaymentForAnotherOrderWithTheSameProviderReferenceIsRefusedWithoutAnError() {
        var customer = UUID.randomUUID();
        var first = Payment.create(UUID.randomUUID(), customer, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);
        var sameIntent = Payment.create(UUID.randomUUID(), customer, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);

        assertThat(asCustomer(customer, () -> repository.insert(first))).isTrue();
        assertThat(asCustomer(customer, () -> repository.insert(sameIntent))).isFalse();
        assertThat(asCustomer(customer, () -> repository.findByOrderIdAndCustomerId(sameIntent.orderId(), customer))).isEmpty();
    }

    @Test
    void anotherCustomerNeverSeesThePayment() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var payment = Payment.create(UUID.randomUUID(), owner, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);
        asCustomer(owner, () -> repository.insert(payment));

        assertThat(asCustomer(stranger, () -> repository.findByOrderIdAndCustomerId(payment.orderId(), stranger))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findByOrderIdAndCustomerId(payment.orderId(), owner))).isEmpty();
    }

    @Test
    void aCustomerCannotInsertAPaymentForSomeoneElse() {
        var alice = UUID.randomUUID();
        var bob = UUID.randomUUID();
        var forBob = Payment.create(UUID.randomUUID(), bob, businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_1", NOON);

        assertThatThrownBy(() -> asCustomer(alice, () -> repository.insert(forBob))).isInstanceOf(DataAccessException.class);
    }

    @Test
    void nothingIsVisibleWithoutACustomerScope() {
        var customer = UUID.randomUUID();
        seed.payment(UUID.randomUUID(), customer, businessA, "PENDING", "pi_1");

        assertThat(countAsPlainApp("paymentscommission.payment")).isZero();
    }

    @Test
    void aVendorTenantSeesOnlyItsOwnBusinessPayments() {
        seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "CAPTURED", "pi_a");
        seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessB, "CAPTURED", "pi_b");
        TenantContext.set(TenantId.of(businessA));

        var visible = new TransactionTemplate(transactionManager).execute(status -> {
            tenantAspect.applyTenantContext();
            return jdbc.queryForList("select provider_reference from paymentscommission.payment", String.class);
        });

        assertThat(visible).containsExactly("pi_a");
    }

    @Test
    void theApplicationRoleCannotTouchTheWebhookEventTable() {
        assertThatThrownBy(() -> asPlainApp(() ->
            jdbc.queryForObject("select count(*) from paymentscommission.payment_webhook_event", Long.class)))
            .isInstanceOf(DataAccessException.class);
        assertThatThrownBy(() -> asPlainApp(() -> jdbc.update("""
            insert into paymentscommission.payment_webhook_event (provider_event_id, event_type, received_at)
            values ('evt_forged', 'PAYMENT_SUCCEEDED', now())
            """)))
            .isInstanceOf(DataAccessException.class);
        assertThat(seed.webhookEventCount()).isZero();
    }

    @Test
    void theApplicationRoleCannotUpdateOrDeletePayments() {
        var customer = UUID.randomUUID();
        var id = seed.payment(UUID.randomUUID(), customer, businessA, "CAPTURED", "pi_1");

        assertThatThrownBy(() -> asPlainApp(() ->
            jdbc.update("update paymentscommission.payment set status = 'REFUNDED' where id = ?", id)))
            .isInstanceOf(DataAccessException.class);
        assertThatThrownBy(() -> asPlainApp(() ->
            jdbc.update("delete from paymentscommission.payment where id = ?", id)))
            .isInstanceOf(DataAccessException.class);
        assertThatThrownBy(() -> asCustomer(customer, () ->
            jdbc.update("update paymentscommission.payment set status = 'REFUNDED' where id = ?", id)))
            .isInstanceOf(DataAccessException.class);
        assertThat(system.findById(id).orElseThrow().status()).isEqualTo(PaymentStatus.CAPTURED);
    }

    @Test
    void aVendorTenantCanReadButNotInsertItsOwnBusinessPayments() {
        seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "CAPTURED", "pi_a");
        var forged = Payment.create(UUID.randomUUID(), UUID.randomUUID(), businessA, Money.of(6890, CurrencyCode.XOF), "STRIPE", "pi_forged", NOON);
        TenantContext.set(TenantId.of(businessA));

        var visible = asTenant(() -> jdbc.queryForList("select provider_reference from paymentscommission.payment", String.class));

        assertThat(visible).containsExactly("pi_a");
        assertThatThrownBy(() -> asTenant(() -> repository.insert(forged))).isInstanceOf(DataAccessException.class);
        assertThat(system.findByProviderReferenceForUpdate("pi_forged")).isEmpty();
    }

    private <T> T asPlainApp(Supplier<T> work) {
        return new TransactionTemplate(transactionManager).execute(status -> work.get());
    }

    private <T> T asTenant(Supplier<T> work) {
        return new TransactionTemplate(transactionManager).execute(status -> {
            tenantAspect.applyTenantContext();
            return work.get();
        });
    }

    @Test
    void theSystemPathLocksSavesAndFindsPaymentsAcrossCustomers() {
        var first = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "PENDING", "pi_1");
        seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessB, "CAPTURED", "pi_2");

        var loaded = system.findByProviderReferenceForUpdate("pi_1");
        var byId = system.findByIdForUpdate(first);

        assertThat(loaded).isPresent();
        assertThat(byId).isPresent();
        assertThat(system.findByProviderReferenceForUpdate("pi_missing")).isEmpty();
        assertThat(system.findByStatus(PaymentStatus.CAPTURED, 10)).extracting(Payment::providerReference).containsExactly("pi_2");
        assertThat(system.findPageByStatus(PaymentStatus.CAPTURED, PageRequest.of(0, 20, 100)).total()).isEqualTo(1);
    }

    @Test
    void paymentsByStatusArePagedByCreationTimeThenIdAfterACursor() {
        var tiedA = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "CAPTURED", "pi_tied_a");
        var tiedB = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessB, "CAPTURED", "pi_tied_b");
        seed.setPaymentCreatedAt(tiedA, NOON.minusSeconds(60));
        seed.setPaymentCreatedAt(tiedB, NOON.minusSeconds(60));
        var earliest = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "CAPTURED", "pi_earliest");
        seed.setPaymentCreatedAt(earliest, NOON.minusSeconds(120));
        var latest = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "CAPTURED", "pi_latest");
        seed.setPaymentCreatedAt(latest, NOON);
        var otherStatus = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "PENDING", "pi_pending");
        seed.setPaymentCreatedAt(otherStatus, NOON.minusSeconds(30));
        var firstTied = tiedA.toString().compareTo(tiedB.toString()) < 0 ? tiedA : tiedB;
        var secondTied = firstTied.equals(tiedA) ? tiedB : tiedA;

        var firstPage = system.findByStatusAfter(PaymentStatus.CAPTURED, null, null, 2);
        var cursor = firstPage.getLast();
        var secondPage = system.findByStatusAfter(PaymentStatus.CAPTURED, cursor.createdAt(), cursor.id(), 2);
        var last = secondPage.getLast();
        var afterEnd = system.findByStatusAfter(PaymentStatus.CAPTURED, last.createdAt(), last.id(), 2);

        assertThat(firstPage).extracting(Payment::id).containsExactly(earliest, firstTied);
        assertThat(secondPage).extracting(Payment::id).containsExactly(secondTied, latest);
        assertThat(afterEnd).isEmpty();
    }

    @Test
    void savingAPaymentPersistsItsTransitions() {
        var id = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "PENDING", "pi_1");
        var payment = system.findByIdForUpdate(id).orElseThrow();
        payment.capture(NOON.plusSeconds(5));
        payment.beginRefund(NOON.plusSeconds(6));
        payment.recordRefundReference("re_1", NOON.plusSeconds(7));

        system.save(payment);

        var reloaded = system.findByIdForUpdate(id).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(PaymentStatus.REFUND_PENDING);
        assertThat(reloaded.refundReference()).isEqualTo("re_1");
        assertThat(reloaded.capturedAt()).isEqualTo(NOON.plusSeconds(5));
    }

    @Test
    void stuckRefundsAreFoundOnlyWithoutAReferenceAndOlderThanTheCutoff() {
        var stuck = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "REFUND_PENDING", "pi_1");
        seed.setPaymentUpdatedAt(stuck, NOON.minusSeconds(300));
        var withReference = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "REFUND_PENDING", "pi_2");
        seed.setPaymentRefundReference(withReference, "re_2");
        seed.setPaymentUpdatedAt(withReference, NOON.minusSeconds(300));
        var recent = seed.payment(UUID.randomUUID(), UUID.randomUUID(), businessA, "REFUND_PENDING", "pi_3");
        seed.setPaymentUpdatedAt(recent, NOON.minusSeconds(5));

        var found = system.findStuckRefunds(NOON.minusSeconds(60), 10);

        assertThat(found).extracting(Payment::id).containsExactly(stuck);
    }

    @Test
    void webhookEventsAreRecordedOnceAndOutcomesStored() {
        assertThat(events.recordIfNew("evt_1", "PAYMENT_SUCCEEDED", NOON)).isTrue();
        assertThat(events.recordIfNew("evt_1", "PAYMENT_SUCCEEDED", NOON)).isFalse();

        events.recordOutcome("evt_1", null, "IGNORED");

        assertThat(seed.webhookEventOutcome("evt_1")).isEqualTo("IGNORED");
    }
}
