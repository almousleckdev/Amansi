package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.Order;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.util.UUID;

public record AdminOrderResponse(UUID customerId, @Nullable String cancelReason, OrderResponse order) {

    public static AdminOrderResponse from(Order order, Duration paymentWindow) {
        var cancelReason = order.cancelReason();
        return new AdminOrderResponse(
            order.customerId(), cancelReason == null ? null : cancelReason.name(),
            OrderResponse.from(order, paymentWindow));
    }
}
