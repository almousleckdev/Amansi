package com.amansi.cartordering.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Set;

public record AdminOrderFilter(
    Set<OrderStatus> statuses, @Nullable String text, @Nullable Instant placedFrom, @Nullable Instant placedBefore) {

    public AdminOrderFilter {
        if (placedFrom != null && placedBefore != null && !placedFrom.isBefore(placedBefore)) {
            throw new IllegalArgumentException("the end of the date range must be after its start");
        }
    }
}
