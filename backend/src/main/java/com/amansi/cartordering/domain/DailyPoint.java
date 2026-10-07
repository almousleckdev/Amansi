package com.amansi.cartordering.domain;

import java.time.LocalDate;

public record DailyPoint(
    LocalDate date, long orders, long foodSales, long total, long refundedFoodSales, long deliveryFees,
    long serviceFees, long driverFees) {
}
