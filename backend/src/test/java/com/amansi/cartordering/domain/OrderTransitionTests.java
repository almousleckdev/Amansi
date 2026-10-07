package com.amansi.cartordering.domain;

import com.amansi.testsupport.PricingFixture;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.junit.jupiter.params.provider.ValueSource;

import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.BiConsumer;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrderTransitionTests {

    private static final Instant NOW = Instant.parse("2026-09-26T12:00:00Z");
    private static final Instant LATER = NOW.plusSeconds(60);
    private static final PricingConfig CONFIG = PricingFixture.defaults();

    private static Order orderIn(OrderStatus status) {
        var line = OrderLine.of(UUID.randomUUID(), "Riz gras", Money.of(3000, CurrencyCode.XOF), 2, List.of());
        var quote = OrderPricing.quote(Money.of(6000, CurrencyCode.XOF), 6400, CONFIG).orElseThrow();
        return Order.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa", "Awa Hamdallaye",
            "AMS-ABCDEFGH", status, new DeliveryAddress(GeoPoint.of(12.6968, -8.0029), "blue gate", null, null),
            quote, List.of(line), NOW, status == OrderStatus.PENDING_PAYMENT ? null : NOW, null, null, null, null,
            null, null, null, NOW);
    }

    private static void assertUnchanged(Order order, OrderStatus status) {
        assertThat(order.status()).isEqualTo(status);
        assertThat(order.updatedAt()).isEqualTo(NOW);
        assertThat(order.acceptedAt()).isNull();
        assertThat(order.preparingAt()).isNull();
        assertThat(order.readyAt()).isNull();
        assertThat(order.rejectedAt()).isNull();
        assertThat(order.cancelledAt()).isNull();
        assertThat(order.cancelReason()).isNull();
        assertThat(order.statusReason()).isNull();
    }

    private static void assertMatrix(
            Set<OrderStatus> allowed, OrderStatus status, BiConsumer<Order, Instant> operation, OrderStatus target) {
        var order = orderIn(status);
        if (allowed.contains(status)) {
            operation.accept(order, LATER);
            assertThat(order.status()).isEqualTo(target);
            assertThat(order.updatedAt()).isEqualTo(LATER);
        } else {
            assertThatThrownBy(() -> operation.accept(order, LATER)).isInstanceOf(ConflictException.class);
            assertUnchanged(order, status);
        }
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void acceptIsOnlyAllowedFromPlaced(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PLACED), status, (order, now) -> order.accept(now, 15), OrderStatus.ACCEPTED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void startPreparingIsOnlyAllowedFromAccepted(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.ACCEPTED), status, Order::startPreparing, OrderStatus.PREPARING);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void markReadyIsOnlyAllowedFromPreparing(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PREPARING), status, Order::markReady, OrderStatus.READY_FOR_PICKUP);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void markDeliveredIsOnlyAllowedFromReadyForPickup(OrderStatus status) {
        assertMatrix(
            EnumSet.of(OrderStatus.READY_FOR_PICKUP), status, Order::markDelivered, OrderStatus.DELIVERED);
    }

    @Test
    void markingDeliveredRecordsWhenItHappened() {
        var order = orderIn(OrderStatus.READY_FOR_PICKUP);

        order.markDelivered(LATER);

        assertThat(order.deliveredAt()).isEqualTo(LATER);
        assertThat(order.updatedAt()).isEqualTo(LATER);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void rejectIsOnlyAllowedFromPlaced(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PLACED), status, (order, now) -> order.reject(now, "closed early"),
            OrderStatus.REJECTED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void vendorCancelIsOnlyAllowedFromAccepted(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.ACCEPTED), status, (order, now) -> order.cancelByVendor(now, "out of rice"),
            OrderStatus.CANCELLED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void customerCancelIsOnlyAllowedUntilTheOrderIsHandedOver(OrderStatus status) {
        assertMatrix(
            EnumSet.of(
                OrderStatus.PENDING_PAYMENT, OrderStatus.PLACED, OrderStatus.ACCEPTED, OrderStatus.PREPARING,
                OrderStatus.READY_FOR_PICKUP),
            status,
            (order, now) -> order.cancel(now, CancelReason.CUSTOMER_REQUEST), OrderStatus.CANCELLED);
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void markPaidIsOnlyAllowedFromPendingPayment(OrderStatus status) {
        assertMatrix(EnumSet.of(OrderStatus.PENDING_PAYMENT), status, Order::markPaid, OrderStatus.PLACED);
    }

    @Test
    void theHappyPathRecordsEveryTimestamp() {
        var order = orderIn(OrderStatus.PLACED);

        order.accept(NOW.plusSeconds(10), 15);
        order.startPreparing(NOW.plusSeconds(20));
        order.markReady(NOW.plusSeconds(30));

        assertThat(order.status()).isEqualTo(OrderStatus.READY_FOR_PICKUP);
        assertThat(order.acceptedAt()).isEqualTo(NOW.plusSeconds(10));
        assertThat(order.preparingAt()).isEqualTo(NOW.plusSeconds(20));
        assertThat(order.readyAt()).isEqualTo(NOW.plusSeconds(30));
        assertThat(order.updatedAt()).isEqualTo(NOW.plusSeconds(30));
        assertThat(order.cancelReason()).isNull();
    }

    @Test
    void rejectingStoresTheTrimmedReasonAndTheTime() {
        var order = orderIn(OrderStatus.PLACED);

        order.reject(LATER, "  closed early today  ");

        assertThat(order.status()).isEqualTo(OrderStatus.REJECTED);
        assertThat(order.rejectedAt()).isEqualTo(LATER);
        assertThat(order.statusReason()).isEqualTo("closed early today");
        assertThat(order.cancelReason()).isNull();
    }

    @Test
    void aVendorCancelStoresTheReasonAndTheVendorCancelReason() {
        var order = orderIn(OrderStatus.ACCEPTED);

        order.cancelByVendor(LATER, "out of rice");

        assertThat(order.status()).isEqualTo(OrderStatus.CANCELLED);
        assertThat(order.cancelledAt()).isEqualTo(LATER);
        assertThat(order.cancelReason()).isEqualTo(CancelReason.VENDOR_CANCELLED);
        assertThat(order.statusReason()).isEqualTo("out of rice");
    }

    @Test
    void reasonsMustBeBetweenOneAndTwoHundredCharactersAfterTrimming() {
        var placed = orderIn(OrderStatus.PLACED);
        var accepted = orderIn(OrderStatus.ACCEPTED);

        assertThatThrownBy(() -> placed.reject(LATER, "   ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> placed.reject(LATER, "x".repeat(201))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> accepted.cancelByVendor(LATER, "")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> accepted.cancelByVendor(LATER, "y".repeat(201))).isInstanceOf(IllegalArgumentException.class);
        assertThat(placed.status()).isEqualTo(OrderStatus.PLACED);
        assertThat(accepted.status()).isEqualTo(OrderStatus.ACCEPTED);

        placed.reject(LATER, "x".repeat(200));
        assertThat(placed.statusReason()).hasSize(200);
    }

    @Test
    void reconstituteRestoresTheVendorFields() {
        var restored = Order.reconstitute(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Chez Awa", "Awa Hamdallaye",
            "AMS-ABCDEFGH", OrderStatus.CANCELLED, new DeliveryAddress(GeoPoint.of(12.6, -8.0), "blue gate", null, null),
            OrderPricing.quote(Money.of(6000, CurrencyCode.XOF), 0, CONFIG).orElseThrow(), List.of(
                OrderLine.of(UUID.randomUUID(), "Riz", Money.of(3000, CurrencyCode.XOF), 2, List.of())),
            NOW, NOW, NOW.plusSeconds(1), NOW.plusSeconds(2), NOW.plusSeconds(3), null, NOW.plusSeconds(4),
            CancelReason.VENDOR_CANCELLED, "out of rice", NOW.plusSeconds(4));

        assertThat(restored.acceptedAt()).isEqualTo(NOW.plusSeconds(1));
        assertThat(restored.preparingAt()).isEqualTo(NOW.plusSeconds(2));
        assertThat(restored.readyAt()).isEqualTo(NOW.plusSeconds(3));
        assertThat(restored.rejectedAt()).isNull();
        assertThat(restored.cancelReason()).isEqualTo(CancelReason.VENDOR_CANCELLED);
        assertThat(restored.statusReason()).isEqualTo("out of rice");
    }

    @Test
    void acceptingRecordsThePreparationTimeAndTheEstimatedReadyTime() {
        var order = orderIn(OrderStatus.PLACED);

        order.accept(LATER, 20);

        assertThat(order.preparationMinutes()).isEqualTo(20);
        assertThat(order.estimatedReadyAt()).isEqualTo(LATER.plusSeconds(20 * 60));
    }

    @ParameterizedTest
    @ValueSource(ints = {-1, 0, 4, 121, 1000})
    void acceptingRefusesAPreparationTimeOutsideTheAllowedRange(int minutes) {
        var order = orderIn(OrderStatus.PLACED);

        assertThatThrownBy(() -> order.accept(LATER, minutes)).isInstanceOf(IllegalArgumentException.class);
        assertUnchanged(order, OrderStatus.PLACED);
    }

    @Test
    void anOrderNotYetAcceptedHasNoEstimatedReadyTime() {
        assertThat(orderIn(OrderStatus.PLACED).estimatedReadyAt()).isNull();
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void expeditingIsOnlyAllowedWhileTheRestaurantIsWorkingOnTheOrder(OrderStatus status) {
        assertMatrix(
            EnumSet.of(OrderStatus.ACCEPTED, OrderStatus.PREPARING), status, Order::requestExpedite,
            status);
    }

    @Test
    void expeditingTwiceKeepsTheFirstRequest() {
        var order = orderIn(OrderStatus.ACCEPTED);

        order.requestExpedite(NOW.plusSeconds(10));
        order.requestExpedite(NOW.plusSeconds(99));

        assertThat(order.expediteRequestedAt()).isEqualTo(NOW.plusSeconds(10));
    }

    @ParameterizedTest
    @EnumSource(OrderStatus.class)
    void deliveryDetailsCanBeChangedUntilTheOrderIsHandedOver(OrderStatus status) {
        var order = orderIn(status);
        var details = new DeliveryDetails("red gate", "Rue 12", null, null, "Floor 2", "Ring twice", "Awa", "+22370000001");

        var allowed = EnumSet.of(
            OrderStatus.PLACED, OrderStatus.ACCEPTED, OrderStatus.PREPARING, OrderStatus.READY_FOR_PICKUP)
            .contains(status);
        if (allowed) {
            order.changeDeliveryDetails(details, LATER);
            assertThat(order.delivery().landmark()).isEqualTo("red gate");
            assertThat(order.delivery().buildingDetails()).isEqualTo("Floor 2");
            assertThat(order.delivery().recipientPhone()).isEqualTo("+22370000001");
            assertThat(order.updatedAt()).isEqualTo(LATER);
        } else {
            assertThatThrownBy(() -> order.changeDeliveryDetails(details, LATER)).isInstanceOf(ConflictException.class);
            assertThat(order.delivery().landmark()).isEqualTo("blue gate");
        }
    }

    @Test
    void changingTheDeliveryDetailsNeverMovesThePin() {
        var order = orderIn(OrderStatus.PLACED);
        var before = order.delivery().pin();

        order.changeDeliveryDetails(new DeliveryDetails("red gate", null, null, null, null, null, null, null), LATER);

        assertThat(order.delivery().pin()).isEqualTo(before);
    }
}
