package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.BusinessBalance;
import java.time.Instant;
import java.util.UUID;

public record BalanceReportResponse(
    UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales, long awaitingPayout,
    Instant lastSaleAt) {

    static BalanceReportResponse of(BusinessBalance balance) {
        return new BalanceReportResponse(
            balance.id(), balance.name(), balance.orders(), balance.grossFoodSales(),
            balance.refundedFoodSales(), balance.awaitingPayout(), balance.lastSaleAt());
    }
}
