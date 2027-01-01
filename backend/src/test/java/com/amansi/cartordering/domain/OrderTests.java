package com.amansi.cartordering.domain;

import com.amansi.testsupport.PricingFixture;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final PricingConfig CONFIG = PricingFixture.defaults();
    private static final UUID CUSTOMER = UUID.randomUUID();
    private static final UUID BUSINESS = UUID.randomUUID();
    private static final UUID LOCATION = UUID.randomUUID();

    private static Money xof(long amount) {
        return Money.of(amount, CurrencyCode.XOF);
    }

    private static OrderLine rizLine() {
        return OrderLine.of(UUID.randomUUID(), "Riz gras", xof(3000), 2,
            List.of(new OrderLineOption(UUID.randomUUID(), "Large", xof(500))));
    }

    private static OrderDraft draft(List<OrderLine> lines, Money subtotal) {
        return new OrderDraft(
            CUSTOMER, BUSINESS, LOCATION, "Chez Awa", "Awa Hamdallaye",
            new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", "Home", "call on arrival"),
            OrderPricing.quote(subtotal, 6400, CONFIG).orElseThrow(), lines);
    }

    private static OrderDraft validDraft() {
        return draft(List.of(rizLine()), xof(6000));
    }

    @Test
    void placeCreatesAPendingPaymentOrderWithTheSnapshot() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThat(order.status()).isEqualTo(OrderStatus.PENDING_PAYMENT);
        assertThat(order.reference()).isEqualTo("AMS-ABCDEFGH");
        assertThat(order.customerId()).isEqualTo(CUSTOMER);
        assertThat(order.businessId()).isEqualTo(BUSINESS);
        assertThat(order.locationId()).isEqualTo(LOCATION);
        assertThat(order.businessDisplayName()).isEqualTo("Chez Awa");
        assertThat(order.locationName()).isEqualTo("Awa Hamdallaye");
        assertThat(order.delivery().landmark()).isEqualTo("blue gate");
        assertThat(order.quote().total()).isEqualTo(xof(6000 + 1500 + 900));
        assertThat(order.lines()).hasSize(1);
        assertThat(order.lines().get(0).lineTotal()).isEqualTo(xof(6000));
        assertThat(order.placedAt()).isEqualTo(NOW);
        assertThat(order.updatedAt()).isEqualTo(NOW);
        assertThat(order.cancelledAt()).isNull();
        assertThat(order.id()).isNotNull();
    }

    @Test
    void placeCreatesAPendingPaymentOrder() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThat(order.status()).isEqualTo(OrderStatus.PENDING_PAYMENT);
        assertThat(order.paidAt()).isNull();
        assertThat(order.cancelReason()).isNull();
    }

    @Test
    void markPaidMovesAPendingOrderToPlaced() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        var later = NOW.plusSeconds(30);

        order.markPaid(later);

        assertThat(order.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(order.paidAt()).isEqualTo(later);
        assertThat(order.updatedAt()).isEqualTo(later);
    }

    @Test
    void markPaidIsRefusedUnlessPending() {
        var placed = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        placed.markPaid(NOW);
        var cancelled = Order.place(validDraft(), "AMS-BCDEFGHJ", NOW);
        cancelled.cancel(NOW, CancelReason.CUSTOMER_REQUEST);

        assertThatThrownBy(() -> placed.markPaid(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> cancelled.markPaid(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aCustomerCancellationKeepsTheReasonTheCustomerGave() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        order.cancelByCustomer(NOW.plusSeconds(1), "  ordered by mistake  ");

        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.cancelReason()).isEqualTo(CancelReason.CUSTOMER_REQUEST);
        assertThat(order.statusReason()).isEqualTo("ordered by mistake");
    }

    @Test
    void aCustomerCancellationWithoutAReasonIsRefused() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThatThrownBy(() -> order.cancelByCustomer(NOW, "   ")).isInstanceOf(IllegalArgumentException.class);
        assertThat(order.status()).isNotEqualTo(OrderStatus.CANCELLED);
    }

    @Test
    void aPendingOrderAndAPlacedOrderCanBeCancelledWithAReason() {
        var pending = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        var placed = Order.place(validDraft(), "AMS-BCDEFGHJ", NOW);
        placed.markPaid(NOW);

        pending.cancel(NOW.plusSeconds(1), CancelReason.PAYMENT_EXPIRED);
        placed.cancel(NOW.plusSeconds(2), CancelReason.CUSTOMER_REQUEST);

        assertThat(pending.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(pending.cancelReason()).isEqualTo(CancelReason.PAYMENT_EXPIRED);
        assertThat(pending.cancelledAt()).isEqualTo(NOW.plusSeconds(1));
        assertThat(placed.cancelReason()).isEqualTo(CancelReason.CUSTOMER_REQUEST);
    }

    @Test
    void aCancelledOrderCannotBeCancelledAgain() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        order.cancel(NOW, CancelReason.CUSTOMER_REQUEST);

        assertThatThrownBy(() -> order.cancel(NOW.plusSeconds(1), CancelReason.CUSTOMER_REQUEST))
            .isInstanceOf(ConflictException.class);
        assertThat(order.cancelledAt()).isEqualTo(NOW);
    }

    @Test
    void aPlacedOrderCanBeCancelledOnce() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);
        var later = NOW.plusSeconds(60);

        order.cancel(later, CancelReason.CUSTOMER_REQUEST);

        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.cancelledAt()).isEqualTo(later);
        assertThat(order.updatedAt()).isEqualTo(later);
        assertThatThrownBy(() -> order.cancel(later.plusSeconds(1), CancelReason.CUSTOMER_REQUEST)).isInstanceOf(ConflictException.class);
        assertThat(order.cancelledAt()).isEqualTo(later);
    }

    @Test
    void theLinesViewCannotBeModified() {
        var order = Order.place(validDraft(), "AMS-ABCDEFGH", NOW);

        assertThatThrownBy(() -> order.lines().clear()).isInstanceOf(UnsupportedOperationException.class);
    }

    @Test
    void aDraftNeedsAtLeastOneLine() {
        assertThatThrownBy(() -> draft(List.of(), xof(0))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aDraftsLinesMustSumToTheQuotedSubtotal() {
        assertThatThrownBy(() -> draft(List.of(rizLine()), xof(5999))).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aLineTotalIsTheUnitPriceTimesTheQuantity() {
        var line = OrderLine.of(UUID.randomUUID(), "Riz", xof(2500), 3, List.of());

        assertThat(line.lineTotal()).isEqualTo(xof(7500));
        assertThatThrownBy(() -> new OrderLine(UUID.randomUUID(), UUID.randomUUID(), "Riz", xof(2500), 3, xof(7000), List.of()))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> OrderLine.of(UUID.randomUUID(), "Riz", xof(2500), 0, List.of()))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void reconstituteRestoresEveryField() {
        var id = UUID.randomUUID();
        var draft = validDraft();

        var restored = Order.reconstitute(
            id, CUSTOMER, BUSINESS, LOCATION, "Chez Awa", "Awa Hamdallaye", "AMS-ABCDEFGH", OrderStatus.CANCELLED,
            draft.delivery(), draft.quote(), draft.lines(), NOW, NOW.plusSeconds(2), null, null, null, null,
            NOW.plusSeconds(5), CancelReason.PAYMENT_EXPIRED, null, NOW.plusSeconds(5));

        assertThat(restored.id()).isEqualTo(id);
        assertThat(restored.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(restored.cancelledAt()).isEqualTo(NOW.plusSeconds(5));
        assertThat(restored.paidAt()).isEqualTo(NOW.plusSeconds(2));
        assertThat(restored.cancelReason()).isEqualTo(CancelReason.PAYMENT_EXPIRED);
        assertThat(restored.lines()).isEqualTo(draft.lines());
    }

    @Test
    void aLineDiscountComesFromAPromotionAndNeverExceedsTheLine() {
        var line = OrderLine.of(UUID.randomUUID(), "Riz", xof(2500), 2, List.of());
        var promotion = UUID.randomUUID();

        assertThat(line.discount()).isEqualTo(xof(0));
        assertThat(line.discountedBy(promotion, 1000).discount()).isEqualTo(xof(1000));
        assertThat(line.discountedBy(promotion, 1000).promotionId()).isEqualTo(promotion);
        assertThatThrownBy(() -> line.discountedBy(promotion, 5001)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> line.discountedBy(promotion, 0)).isInstanceOf(IllegalArgumentException.class);
    }
}
