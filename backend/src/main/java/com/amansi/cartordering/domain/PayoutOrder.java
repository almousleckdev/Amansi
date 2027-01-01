package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record PayoutOrder(
    UUID id, String reference, String locationName, String status, long foodSales, Instant paidAt) {

    public boolean refunded() {
        return OrderStatus.CANCELLED.name().equals(status) || OrderStatus.REJECTED.name().equals(status);
    }
}
