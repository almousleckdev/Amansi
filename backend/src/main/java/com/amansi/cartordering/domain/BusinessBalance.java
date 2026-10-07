package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record BusinessBalance(
    UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales, Instant lastSaleAt) {

    public long awaitingPayout() {
        return grossFoodSales - refundedFoodSales;
    }
}
