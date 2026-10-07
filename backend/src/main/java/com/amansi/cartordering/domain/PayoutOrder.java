package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record PayoutOrder(
    UUID id, String reference, String locationName, OrderStatus status, long foodSales, Instant paidAt) {

    public boolean refunded() {
        return status == OrderStatus.CANCELLED || status == OrderStatus.REJECTED;
    }
}
