package com.amansi.cartordering.infrastructure;

import com.amansi.testsupport.PricingFixture;
import com.amansi.cartordering.domain.DeliveryAddress;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderPricing;
import com.amansi.cartordering.domain.OrderQuote;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.PricingConfig;
import com.amansi.cartordering.domain.VendorOrderRepository;
import com.amansi.cartordering.domain.VendorOrderSort;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScopedTransactionAspect;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Supplier;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class VendorOrderRepositoryIntegrationTests extends PostgresIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.hikari.maximum-pool-size", () -> "1");
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final Set<OrderStatus> ALL_PAID = EnumSet.complementOf(EnumSet.of(OrderStatus.PENDING_PAYMENT));
    private static final PricingConfig CONFIG = PricingFixture.defaults();

    @Autowired
    VendorOrderRepository repository;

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
        TenantContext.clear();
    }

    private <T> T asTenant(UUID business, Supplier<T> work) {
        TenantContext.set(TenantId.of(business));
        try {
            return new TransactionTemplate(transactionManager).execute(status -> {
                tenantAspect.applyTenantContext();
                return work.get();
            });
        } finally {
            TenantContext.clear();
        }
    }

    private UUID paidOrder(UUID business, String reference, String status, Instant paidAt) {
        var location = business.equals(businessA) ? locationA : locationB;
        var id = seed.orderWithTotal(UUID.randomUUID(), business, location, reference, status, 6890, paidAt);
        var line = seed.orderLine(id, business, UUID.randomUUID(), 2, 2500);
        seed.orderLineOption(line, business, UUID.randomUUID());
        seed.markOrderPaid(id, paidAt);
        seed.setOrderStatus(id, status);
        return id;
    }

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static DeliveryAddress delivery() {
        return new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null);
    }

    private static OrderQuote quote() {
        return OrderPricing.quote(xof(6000), 6400, CONFIG).orElseThrow();
    }

    private static OrderLine line() {
        return OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 2, List.of());
    }

    @Test
    void aTenantListsOnlyItsOwnPaidOrdersNewestFirst() {
        var older = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(120));
        var newer = paidOrder(businessA, "AMS-BBBBBBBB", "ACCEPTED", NOON.minusSeconds(60));
        paidOrder(businessB, "AMS-CCCCCCCC", "PLACED", NOON);

        var page = asTenant(businessA, () -> repository.list(ALL_PAID, VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));

        assertThat(page.items()).extracting(Order::id).containsExactly(newer, older);
        assertThat(page.total()).isEqualTo(2);
    }

    @Test
    void oldestFirstAndPagingAndTheStatusFilterWork() {
        var first = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(300));
        var second = paidOrder(businessA, "AMS-BBBBBBBB", "PLACED", NOON.minusSeconds(200));
        paidOrder(businessA, "AMS-CCCCCCCC", "READY_FOR_PICKUP", NOON.minusSeconds(100));

        var oldest = asTenant(businessA, () -> repository.list(Set.of(OrderStatus.PLACED), VendorOrderSort.OLDEST, PageRequest.of(0, 1, 50)));
        var secondPage = asTenant(businessA, () -> repository.list(Set.of(OrderStatus.PLACED), VendorOrderSort.OLDEST, PageRequest.of(1, 1, 50)));

        assertThat(oldest.items()).extracting(Order::id).containsExactly(first);
        assertThat(secondPage.items()).extracting(Order::id).containsExactly(second);
        assertThat(oldest.total()).isEqualTo(2);
    }

    @Test
    void anUnpaidOrderIsNeverListedFoundOrCountedEvenIfAskedFor() {
        var unpaid = seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-DDDDDDDD", "PENDING_PAYMENT", 6890, NOON);

        var listed = asTenant(businessA, () -> repository.list(EnumSet.allOf(OrderStatus.class), VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));
        var found = asTenant(businessA, () -> repository.findById(unpaid));
        var counts = asTenant(businessA, () -> repository.counts());

        assertThat(listed.items()).isEmpty();
        assertThat(found).isEmpty();
        assertThat(counts).doesNotContainKey(OrderStatus.PENDING_PAYMENT);
    }

    @Test
    void anotherBusinessesOrderIsInvisibleAndCannotBeUpdated() {
        var foreign = paidOrder(businessB, "AMS-EEEEEEEE", "PLACED", NOON);

        var found = asTenant(businessA, () -> repository.findById(foreign));
        var updated = asTenant(businessA, () -> {
            var order = Order.reconstitute(
                foreign, UUID.randomUUID(), businessB, locationB, "Chez Bakary", "Bakary ACI", "AMS-EEEEEEEE",
                OrderStatus.ACCEPTED, delivery(), quote(), List.of(line()), NOON, NOON, NOON, null, null, null, null,
                null, null, NOON);
            return repository.update(order, OrderStatus.PLACED);
        });

        assertThat(found).isEmpty();
        assertThat(updated).isFalse();
        assertThat(seed.orderStatus(foreign)).isEqualTo("PLACED");
    }

    @Test
    void withoutATenantScopeNothingIsVisible() {
        paidOrder(businessA, "AMS-FFFFFFFF", "PLACED", NOON);

        var page = new TransactionTemplate(transactionManager).execute(status ->
            repository.list(ALL_PAID, VendorOrderSort.NEWEST, PageRequest.of(0, 20, 50)));

        assertThat(page.items()).isEmpty();
    }

    @Test
    void countsGroupTheBusinessOrdersByStatus() {
        paidOrder(businessA, "AMS-GGGGGGGG", "PLACED", NOON);
        paidOrder(businessA, "AMS-HHHHHHHH", "PLACED", NOON);
        paidOrder(businessA, "AMS-JJJJJJJJ", "REJECTED", NOON);
        paidOrder(businessB, "AMS-KKKKKKKK", "PLACED", NOON);

        var counts = asTenant(businessA, () -> repository.counts());

        assertThat(counts).containsEntry(OrderStatus.PLACED, 2L).containsEntry(OrderStatus.REJECTED, 1L);
    }

    @Test
    void anOrderLoadsWithItsLinesAndOptions() {
        var id = paidOrder(businessA, "AMS-LLLLLLLL", "PLACED", NOON);

        var order = asTenant(businessA, () -> repository.findById(id)).orElseThrow();

        assertThat(order.lines()).hasSize(1);
        assertThat(order.lines().get(0).productName()).isEqualTo("Riz gras");
        assertThat(order.lines().get(0).options()).hasSize(1);
        assertThat(order.quote().subtotal().amountMinorUnits()).isEqualTo(5000);
    }

    @Test
    void updateIsCompareAndSetAndPersistsTheVendorFields() {
        var id = paidOrder(businessA, "AMS-MMMMMMMM", "PLACED", NOON);
        var order = asTenant(businessA, () -> repository.findById(id)).orElseThrow();
        order.reject(NOON.plusSeconds(30), "closed early");

        var lost = asTenant(businessA, () -> repository.update(order, OrderStatus.ACCEPTED));
        var won = asTenant(businessA, () -> repository.update(order, OrderStatus.PLACED));

        assertThat(lost).isFalse();
        assertThat(won).isTrue();
        var reloaded = asTenant(businessA, () -> repository.findById(id)).orElseThrow();
        assertThat(reloaded.status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(reloaded.rejectedAt()).isEqualTo(NOON.plusSeconds(30));
        assertThat(reloaded.statusReason()).isEqualTo("closed early");
    }
}
