package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.DailyPoint;
import java.time.LocalDate;
import java.util.List;

public record DayReportResponse(
    LocalDate date, long orders, long foodSales, long total, long refundedFoodSales, long deliveryFees,
    long serviceFees, long driverFees) {

    static List<DayReportResponse> of(List<DailyPoint> points) {
        return points.stream()
            .map(point -> new DayReportResponse(
                point.date(), point.orders(), point.foodSales(), point.total(), point.refundedFoodSales(),
                point.deliveryFees(), point.serviceFees(), point.driverFees()))
            .toList();
    }
}
