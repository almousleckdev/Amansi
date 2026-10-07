package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.LocationBalance;

import java.util.UUID;

public record LocationBalanceResponse(
    UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales, long awaitingPayout) {

    static LocationBalanceResponse of(LocationBalance balance) {
        return new LocationBalanceResponse(
            balance.id(), balance.name(), balance.orders(), balance.grossFoodSales(), balance.refundedFoodSales(),
            balance.awaitingPayout());
    }
}
