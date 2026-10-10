package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
class OrderSystemRepositoryIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");

    @Autowired
    OrderSystemRepository system;

    StorefrontSeed seed;
    UUID business;
    UUID location;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
    }

    private UUID order(String reference, String status, Instant placedAt) {
        return seed.orderWithTotal(UUID.randomUUID(), business, location, reference, status, 6890, placedAt);
    }

    @Test
    void markPaidMovesAPendingOrderToPlacedOnce() {
        var id = order("AMS-AAAAAAAA", "PENDING_PAYMENT", NOON);

        assertThat(system.markPaid(id, NOON.plusSeconds(5))).isTrue();
        assertThat(seed.orderStatus(id)).isEqualTo("PLACED");
        assertThat(system.markPaid(id, NOON.plusSeconds(6))).isFalse();
    }

    @Test
    void markPaidNeverRevivesACancelledOrder() {
        var id = order("AMS-BBBBBBBB", "CANCELLED", NOON);

        assertThat(system.markPaid(id, NOON)).isFalse();
        assertThat(seed.orderStatus(id)).isEqualTo("CANCELLED");
    }

    @Test
    void statusOfReportsTheCurrentStatusOrNothing() {
        var id = order("AMS-CCCCCCCC", "PLACED", NOON);

        assertThat(system.statusOf(id)).contains(OrderStatus.PLACED);
        assertThat(system.statusOf(UUID.randomUUID())).isEmpty();
    }

    @Test
    void expiryCancelsOnlyOldPendingOrders() {
        var old = order("AMS-DDDDDDDD", "PENDING_PAYMENT", NOON.minusSeconds(3600));
        var fresh = order("AMS-EEEEEEEE", "PENDING_PAYMENT", NOON.minusSeconds(60));
        var paid = order("AMS-FFFFFFFF", "PLACED", NOON.minusSeconds(7200));
        var cancelled = order("AMS-GGGGGGGG", "CANCELLED", NOON.minusSeconds(7200));

        var expired = system.expireUnpaid(NOON.minusSeconds(900), NOON);

        assertThat(expired).isEqualTo(1);
        assertThat(seed.orderStatus(old)).isEqualTo("CANCELLED");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.orderStatus(paid)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(cancelled)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(old)).isEqualTo("PAYMENT_EXPIRED");
    }

    private UUID paidOrder(String reference, String status, Instant paidAt) {
        var id = order(reference, "PLACED", NOON.minusSeconds(3600));
        seed.markOrderPaid(id, paidAt);
        seed.setOrderStatus(id, status);
        return id;
    }

    @Test
    void unansweredPaidOrdersOlderThanTheCutoffAreCancelledWithTheReason() {
        var stale = paidOrder("AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(1200));
        var fresh = paidOrder("AMS-BBBBBBBB", "PLACED", NOON.minusSeconds(60));
        var accepted = paidOrder("AMS-CCCCCCCC", "ACCEPTED", NOON.minusSeconds(1200));
        var rejected = paidOrder("AMS-DDDDDDDD", "REJECTED", NOON.minusSeconds(1200));
        var unpaid = order("AMS-EEEEEEEE", "PENDING_PAYMENT", NOON.minusSeconds(3600));

        var cancelled = system.expireUnansweredPaid(NOON.minusSeconds(900), NOON);

        assertThat(cancelled).isEqualTo(1);
        assertThat(seed.orderStatus(stale)).isEqualTo("CANCELLED");
        assertThat(seed.orderCancelReason(stale)).isEqualTo("VENDOR_NO_RESPONSE");
        assertThat(seed.orderStatus(fresh)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(accepted)).isEqualTo("ACCEPTED");
        assertThat(seed.orderStatus(rejected)).isEqualTo("REJECTED");
        assertThat(seed.orderStatus(unpaid)).isEqualTo("PENDING_PAYMENT");
    }

    @Test
    void theCutoffIsStrictSoAnOrderPaidExactlyAtItIsKept() {
        var boundary = paidOrder("AMS-FFFFFFFF", "PLACED", NOON.minusSeconds(900));

        var cancelled = system.expireUnansweredPaid(NOON.minusSeconds(900), NOON);

        assertThat(cancelled).isZero();
        assertThat(seed.orderStatus(boundary)).isEqualTo("PLACED");
    }

    @Test
    void closedWithoutFulfilmentCoversCancelledAndRejectedOnly() {
        var cancelled = order("AMS-GGGGGGGG", "CANCELLED", NOON);
        var rejected = order("AMS-HHHHHHHH", "REJECTED", NOON);
        var placed = order("AMS-JJJJJJJJ", "PLACED", NOON);
        var accepted = order("AMS-KKKKKKKK", "ACCEPTED", NOON);
        var preparing = order("AMS-LLLLLLLL", "PREPARING", NOON);
        var ready = order("AMS-MMMMMMMM", "READY_FOR_PICKUP", NOON);
        var pending = order("AMS-NNNNNNNN", "PENDING_PAYMENT", NOON);

        var result = system.closedWithoutFulfilmentAmong(
            Set.of(cancelled, rejected, placed, accepted, preparing, ready, pending, UUID.randomUUID()));

        assertThat(result).containsExactlyInAnyOrder(cancelled, rejected);
        assertThat(system.closedWithoutFulfilmentAmong(Set.of())).isEmpty();
    }
}
