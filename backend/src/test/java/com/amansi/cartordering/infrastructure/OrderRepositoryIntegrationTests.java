package com.amansi.cartordering.infrastructure;

import com.amansi.testsupport.PricingFixture;
import com.amansi.cartordering.domain.CancelReason;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderDraft;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderRepository;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.CustomerScopedRunner;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.BadSqlGrammarException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@Import(CustomerScopedRunner.class)
class OrderRepositoryIntegrationTests extends PostgresIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final PricingConfig CONFIG = PricingFixture.defaults();

    @Autowired
    OrderRepository repository;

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
    UUID locationA;
    UUID locationB;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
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

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static Order order(UUID customer, UUID business, UUID location, String reference, Instant placedAt) {
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 2,
            List.of(new OrderLineOption(UUID.randomUUID(), "Large", xof(500)), new OrderLineOption(UUID.randomUUID(), "Egg", xof(200))));
        var draft = new OrderDraft(
            customer, business, location, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate near Total", "Home", "call on arrival"),
            OrderPricing.quote(xof(6000), 6400, CONFIG).orElseThrow(), List.of(line));
        return Order.place(draft, reference, placedAt);
    }

    private long countAsPlainApp(String table) {
        return new TransactionTemplate(transactionManager).execute(status ->
            jdbc.queryForObject("select count(*) from " + table, Long.class));
    }

    @Test
    void aSavedOrderRoundTripsWithItsSnapshot() {
        var customer = UUID.randomUUID();
        var order = order(customer, businessA, locationA, "AMS-ABCDEFGH", NOON);

        var inserted = asCustomer(customer, () -> repository.insert(order, null));
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();

        assertThat(inserted).isTrue();
        assertThat(loaded.id()).isEqualTo(order.id());
        assertThat(loaded.customerId()).isEqualTo(customer);
        assertThat(loaded.businessId()).isEqualTo(businessA);
        assertThat(loaded.locationId()).isEqualTo(locationA);
        assertThat(loaded.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(loaded.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(loaded.reference()).isEqualTo("AMS-ABCDEFGH");
        assertThat(loaded.status()).isEqualTo(OrderStatus.PENDING_PAYMENT);
        assertThat(loaded.delivery().pin()).isEqualTo(GeoPoint.of(12.6968, -8.0029));
        assertThat(loaded.delivery().landmark()).isEqualTo("blue gate near Total");
        assertThat(loaded.delivery().label()).isEqualTo("Home");
        assertThat(loaded.delivery().note()).isEqualTo("call on arrival");
        assertThat(loaded.quote()).isEqualTo(order.quote());
        assertThat(loaded.quote().driverFee()).isEqualTo(xof(0));
        assertThat(loaded.placedAt()).isEqualTo(NOON);
        assertThat(loaded.cancelledAt()).isNull();
        assertThat(loaded.lines()).hasSize(1);
        var line = loaded.lines().get(0);
        assertThat(line.id()).isEqualTo(order.lines().get(0).id());
        assertThat(line.productName()).isEqualTo("Riz gras");
        assertThat(line.unitPrice()).isEqualTo(xof(3000));
        assertThat(line.quantity()).isEqualTo(2);
        assertThat(line.lineTotal()).isEqualTo(xof(6000));
        assertThat(line.options()).containsExactlyInAnyOrderElementsOf(order.lines().get(0).options());
    }

    @Test
    void anAbsentLabelAndNoteRoundTripAsNull() {
        var customer = UUID.randomUUID();
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 1, List.of());
        var draft = new OrderDraft(
            customer, businessA, locationA, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null),
            OrderPricing.quote(xof(3000), 0, CONFIG).orElseThrow(), List.of(line));
        var order = Order.place(draft, "AMS-ABCDEFGH", NOON);

        asCustomer(customer, () -> repository.insert(order, null));
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();

        assertThat(loaded.delivery().label()).isNull();
        assertThat(loaded.delivery().note()).isNull();
        assertThat(loaded.lines().get(0).options()).isEmpty();
    }

    @Test
    void aCollidingReferenceInsertsNothingAndReturnsFalse() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        asCustomer(first, () -> repository.insert(order(first, businessA, locationA, "AMS-ABCDEFGH", NOON), null));
        var clash = order(second, businessB, locationB, "AMS-ABCDEFGH", NOON);

        var inserted = asCustomer(second, () -> repository.insert(clash, null));

        assertThat(inserted).isFalse();
        assertThat(asCustomer(second, () -> repository.findByIdAndCustomerId(clash.id(), second))).isEmpty();
        assertThat(asCustomer(second, () -> repository.findByCustomerId(second, false, PageRequest.of(0, 20, 50)).items())).isEmpty();
    }

    @Test
    void cancellingIsPersistedAndUpdatedAtChanges() {
        var customer = UUID.randomUUID();
        var order = order(customer, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(customer, () -> repository.insert(order, null));
        var later = NOON.plusSeconds(90);
        order.cancel(later, CancelReason.CUSTOMER_REQUEST);

        var updated = asCustomer(customer, () -> repository.update(order, OrderStatus.PENDING_PAYMENT));

        assertThat(updated).isTrue();
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();
        assertThat(loaded.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(loaded.cancelledAt()).isEqualTo(later);
        assertThat(loaded.updatedAt()).isEqualTo(later);
    }

    @Test
    void updatingAnotherCustomersOrderReturnsFalseAndChangesNothing() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var order = order(owner, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(owner, () -> repository.insert(order, null));
        var hijack = Order.reconstitute(
            order.id(), stranger, businessA, locationA, "Chez Awa", "Awa Hamdallaye", "AMS-ABCDEFGH", OrderStatus.CANCELLED,
            order.delivery(), order.quote(), order.lines(), NOON, null, null, null, null, null,
            NOON.plusSeconds(60), CancelReason.CUSTOMER_REQUEST, null, NOON.plusSeconds(60));

        var updated = asCustomer(stranger, () -> repository.update(hijack, OrderStatus.PENDING_PAYMENT));

        assertThat(updated).isFalse();

        var reloaded = asCustomer(owner, () -> repository.findByIdAndCustomerId(order.id(), owner)).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(OrderStatus.PENDING_PAYMENT);
        assertThat(reloaded.cancelledAt()).isNull();
    }

    @Test
    void aStaleExpectedStatusLosesTheUpdate() {
        var customer = UUID.randomUUID();
        var order = order(customer, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(customer, () -> repository.insert(order, null));
        order.cancel(NOON.plusSeconds(30), CancelReason.CUSTOMER_REQUEST);

        var lost = asCustomer(customer, () -> repository.update(order, OrderStatus.PLACED));
        var won = asCustomer(customer, () -> repository.update(order, OrderStatus.PENDING_PAYMENT));

        assertThat(lost).isFalse();
        assertThat(won).isTrue();
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(order.id(), customer)).orElseThrow();
        assertThat(loaded.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(loaded.cancelReason()).isEqualTo(CancelReason.CUSTOMER_REQUEST);
    }

    @Test
    void paidAtAndCancelReasonRoundTrip() {
        var customer = UUID.randomUUID();
        var paid = order(customer, businessA, locationA, "AMS-BCDEFGHJ", NOON);
        paid.markPaid(NOON.plusSeconds(10));
        asCustomer(customer, () -> repository.insert(paid, null));

        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(paid.id(), customer)).orElseThrow();

        assertThat(loaded.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(loaded.paidAt()).isEqualTo(NOON.plusSeconds(10));
        assertThat(loaded.cancelReason()).isNull();
    }

    @Test
    void theVendorFieldsRoundTripThroughInsertAndUpdate() {
        var customer = UUID.randomUUID();
        var base = order(customer, businessA, locationA, "AMS-VVVVVVVV", NOON);
        var accepted = NOON.plusSeconds(10);
        var preparing = NOON.plusSeconds(20);
        var ready = NOON.plusSeconds(30);
        var rejected = NOON.plusSeconds(40);
        var stored = Order.reconstitute(
            base.id(), customer, businessA, locationA, "Chez Awa", "Awa Hamdallaye", "AMS-VVVVVVVV", OrderStatus.PLACED,
            base.delivery(), base.quote(), base.lines(), NOON, NOON, accepted, preparing, ready, rejected, null, null,
            "out of rice", NOON);

        asCustomer(customer, () -> repository.insert(stored, null));
        var loaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(stored.id(), customer)).orElseThrow();

        assertThat(loaded.acceptedAt()).isEqualTo(accepted);
        assertThat(loaded.preparingAt()).isEqualTo(preparing);
        assertThat(loaded.readyAt()).isEqualTo(ready);
        assertThat(loaded.rejectedAt()).isEqualTo(rejected);
        assertThat(loaded.statusReason()).isEqualTo("out of rice");

        var changed = Order.reconstitute(
            base.id(), customer, businessA, locationA, "Chez Awa", "Awa Hamdallaye", "AMS-VVVVVVVV", OrderStatus.REJECTED,
            base.delivery(), base.quote(), base.lines(), NOON, NOON, accepted.plusSeconds(1), preparing.plusSeconds(1),
            ready.plusSeconds(1), rejected.plusSeconds(1), null, null, "closed early", NOON.plusSeconds(50));

        var updated = asCustomer(customer, () -> repository.update(changed, OrderStatus.PLACED));
        var reloaded = asCustomer(customer, () -> repository.findByIdAndCustomerId(stored.id(), customer)).orElseThrow();

        assertThat(updated).isTrue();
        assertThat(reloaded.status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(reloaded.acceptedAt()).isEqualTo(accepted.plusSeconds(1));
        assertThat(reloaded.preparingAt()).isEqualTo(preparing.plusSeconds(1));
        assertThat(reloaded.readyAt()).isEqualTo(ready.plusSeconds(1));
        assertThat(reloaded.rejectedAt()).isEqualTo(rejected.plusSeconds(1));
        assertThat(reloaded.statusReason()).isEqualTo("closed early");
    }

    @Test
    void theListIsNewestFirstThenIdAndPagedWithATotal() {
        var customer = UUID.randomUUID();
        var oldest = order(customer, businessA, locationA, "AMS-AAAAAAAA", NOON);
        var middle = order(customer, businessA, locationA, "AMS-BBBBBBBB", NOON.plusSeconds(60));
        var newest = order(customer, businessA, locationA, "AMS-CCCCCCCC", NOON.plusSeconds(120));
        for (var order : List.of(middle, oldest, newest)) {
            asCustomer(customer, () -> repository.insert(order, null));
        }

        var firstPage = asCustomer(customer, () -> repository.findByCustomerId(customer, false, PageRequest.of(0, 2, 50)));
        var secondPage = asCustomer(customer, () -> repository.findByCustomerId(customer, false, PageRequest.of(1, 2, 50)));
        var beyond = asCustomer(customer, () -> repository.findByCustomerId(customer, false, PageRequest.of(5, 2, 50)));

        assertThat(firstPage.items()).extracting(Order::reference).containsExactly("AMS-CCCCCCCC", "AMS-BBBBBBBB");
        assertThat(secondPage.items()).extracting(Order::reference).containsExactly("AMS-AAAAAAAA");
        assertThat(firstPage.total()).isEqualTo(3);
        assertThat(secondPage.total()).isEqualTo(3);
        assertThat(beyond.items()).isEmpty();
        assertThat(beyond.total()).isEqualTo(3);
        assertThat(firstPage.items().get(0).lines()).hasSize(1);
        assertThat(firstPage.items().get(0).lines().get(0).options()).hasSize(2);
    }

    @Test
    void anotherCustomerNeverSeesTheOrder() {
        var owner = UUID.randomUUID();
        var stranger = UUID.randomUUID();
        var order = order(owner, businessA, locationA, "AMS-ABCDEFGH", NOON);
        asCustomer(owner, () -> repository.insert(order, null));

        assertThat(asCustomer(stranger, () -> repository.findByIdAndCustomerId(order.id(), stranger))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findByIdAndCustomerId(order.id(), owner))).isEmpty();
        assertThat(asCustomer(stranger, () -> repository.findByCustomerId(owner, false, PageRequest.of(0, 20, 50)).items())).isEmpty();
        assertThat(asCustomer(owner, () -> repository.findByIdAndCustomerId(order.id(), owner))).isPresent();
    }

    @Test
    void nothingIsVisibleWithoutACustomerScope() {
        var customer = UUID.randomUUID();
        var seeded = seed.order(customer, businessA, locationA, "AMS-ABCDEFGH", "PLACED");
        var line = seed.orderLine(seeded, businessA, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(line, businessA, UUID.randomUUID());

        assertThat(countAsPlainApp("cartordering.orders")).isZero();
        assertThat(countAsPlainApp("cartordering.order_line")).isZero();
        assertThat(countAsPlainApp("cartordering.order_line_option")).isZero();
    }

    @Test
    void theCustomerScopeShowsOnlyThatCustomersRowsAndDoesNotLeak() {
        var mine = UUID.randomUUID();
        var theirs = UUID.randomUUID();
        var myOrder = seed.order(mine, businessA, locationA, "AMS-AAAAAAAA", "PLACED");
        var theirOrder = seed.order(theirs, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var myLine = seed.orderLine(myOrder, businessA, UUID.randomUUID(), 1, 1000);
        seed.orderLine(theirOrder, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(myLine, businessA, UUID.randomUUID());

        var visible = asCustomer(mine, () -> List.of(
            jdbc.queryForObject("select count(*) from cartordering.orders", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.order_line", Long.class),
            jdbc.queryForObject("select count(*) from cartordering.order_line_option", Long.class)));

        assertThat(visible).containsExactly(1L, 1L, 1L);
        assertThat(countAsPlainApp("cartordering.orders")).isZero();
    }

    @Test
    void aVendorTenantSeesOnlyItsOwnBusinessOrdersLinesAndOptions() {
        var customerOne = UUID.randomUUID();
        var customerTwo = UUID.randomUUID();
        var orderA = seed.order(customerOne, businessA, locationA, "AMS-AAAAAAAA", "PLACED");
        var orderB = seed.order(customerTwo, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var lineA = seed.orderLine(orderA, businessA, UUID.randomUUID(), 1, 1000);
        var lineB = seed.orderLine(orderB, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(lineA, businessA, UUID.randomUUID());
        seed.orderLineOption(lineB, businessB, UUID.randomUUID());
        TenantContext.set(TenantId.of(businessA));

        var visible = new TransactionTemplate(transactionManager).execute(status -> {
            tenantAspect.applyTenantContext();
            return List.of(
                jdbc.queryForList("select customer_id from cartordering.orders", UUID.class),
                jdbc.queryForList("select id from cartordering.order_line", UUID.class),
                jdbc.queryForList("select id from cartordering.order_line_option", UUID.class));
        });

        assertThat(visible.get(0)).containsExactly(customerOne);
        assertThat(visible.get(1)).containsExactly(lineA);
        assertThat(visible.get(2)).hasSize(1);
    }

    @Test
    void childRowsWhoseBusinessDiffersFromTheirParentsAreNotVisible() {
        var customer = UUID.randomUUID();
        var seeded = seed.order(customer, businessA, locationA, "AMS-ABCDEFGH", "PLACED");
        var good = seed.orderLine(seeded, businessA, UUID.randomUUID(), 1, 1000);
        var mismatched = seed.orderLine(seeded, businessB, UUID.randomUUID(), 1, 1000);
        seed.orderLineOption(good, businessA, UUID.randomUUID());
        seed.orderLineOption(good, businessB, UUID.randomUUID());
        seed.orderLineOption(mismatched, businessB, UUID.randomUUID());

        var lines = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.order_line", Long.class));
        var options = asCustomer(customer, () -> jdbc.queryForObject("select count(*) from cartordering.order_line_option", Long.class));

        assertThat(lines).isEqualTo(1);
        assertThat(options).isEqualTo(1);
    }

    @Test
    void aCustomerCannotWriteAnotherCustomersOrderRows() {
        var alice = UUID.randomUUID();
        var bob = UUID.randomUUID();
        var bobsOrder = seed.order(bob, businessB, locationB, "AMS-BBBBBBBB", "PLACED");
        var bobsLine = seed.orderLine(bobsOrder, businessB, UUID.randomUUID(), 3, 1000);
        var bobsOption = UUID.randomUUID();
        seed.orderLineOption(bobsLine, businessB, bobsOption);

        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.order_line
                (id, order_id, business_id, product_id, product_name, unit_price_minor_units, quantity,
                 line_total_minor_units, position)
            values (?, ?, ?, ?, 'x', 1, 1, 1, 0)
            """, UUID.randomUUID(), bobsOrder, businessB, UUID.randomUUID())))
            .isInstanceOf(BadSqlGrammarException.class);
        assertThatThrownBy(() -> asCustomer(alice, () -> jdbc.update("""
            insert into cartordering.order_line_option
                (id, order_line_id, business_id, option_id, option_name, price_delta_minor_units)
            values (?, ?, ?, ?, 'x', 1)
            """, UUID.randomUUID(), bobsLine, businessB, UUID.randomUUID())))
            .isInstanceOf(BadSqlGrammarException.class);

        var changed = asCustomer(alice, () -> List.of(
            jdbc.update("update cartordering.order_line set quantity = 9 where id = ?", bobsLine),
            jdbc.update("update cartordering.orders set status = 'CANCELLED' where id = ?", bobsOrder),
            jdbc.update("delete from cartordering.order_line_option where order_line_id = ?", bobsLine),
            jdbc.update("delete from cartordering.order_line where id = ?", bobsLine),
            jdbc.update("delete from cartordering.orders where id = ?", bobsOrder)));
        assertThat(changed).containsExactly(0, 0, 0, 0, 0);

        var bobsRows = asCustomer(bob, () -> List.of(
            jdbc.queryForObject("select status from cartordering.orders where id = ?", String.class, bobsOrder),
            jdbc.queryForObject("select quantity from cartordering.order_line where id = ?", Integer.class, bobsLine),
            jdbc.queryForObject("select count(*) from cartordering.order_line_option where order_line_id = ?", Long.class, bobsLine)));
        assertThat(bobsRows).containsExactly("PLACED", 3, 1L);
    }
}
