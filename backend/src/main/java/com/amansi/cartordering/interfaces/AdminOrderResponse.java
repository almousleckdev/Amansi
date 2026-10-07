package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.Order;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.util.UUID;

public record AdminOrderResponse(
    UUID customerId, @Nullable String cancelReason, long driverFee, long platformFundedDiscount, long vendorFundedDiscount,
    OrderResponse order) {

    public static AdminOrderResponse from(Order order, Duration paymentWindow) {
        var cancelReason = order.cancelReason();
        return new AdminOrderResponse(
            order.customerId(), cancelReason == null ? null : cancelReason.name(),
            order.quote().driverFee().amountMinorUnits(),
            order.discounts().stream().mapToLong(discount -> discount.platformFunded().amountMinorUnits()).sum(),
            order.discounts().stream().mapToLong(discount -> discount.vendorFunded().amountMinorUnits()).sum(),
            OrderResponse.from(order, paymentWindow));
    }
}
