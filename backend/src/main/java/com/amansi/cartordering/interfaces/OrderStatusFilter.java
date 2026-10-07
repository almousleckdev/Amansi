package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.OrderStatus;
import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;

final class OrderStatusFilter {

    private OrderStatusFilter() {
    }

    static Set<OrderStatus> parse(@Nullable String status) {
        var statuses = EnumSet.noneOf(OrderStatus.class);
        if (status == null || status.isBlank()) {
            return statuses;
        }
        try {
            Arrays.stream(status.split(",")).map(String::trim).map(OrderStatus::valueOf).forEach(statuses::add);
            return statuses;
        } catch (IllegalArgumentException unknown) {
            throw new IllegalArgumentException("unknown order status");
        }
    }
}
