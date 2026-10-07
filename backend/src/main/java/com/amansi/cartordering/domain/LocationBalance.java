package com.amansi.cartordering.domain;

import java.util.UUID;

public record LocationBalance(UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales) {

    public long awaitingPayout() {
        return grossFoodSales - refundedFoodSales;
    }
}
