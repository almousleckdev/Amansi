package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.SalesFigures;

public record FiguresReportResponse(
    long orders, long foodSales, long total, long deliveryFees, long serviceFees, long driverFees,
    long averageOrder, long refundedOrders, long refundedFoodSales, long grossFoodSales) {

    static FiguresReportResponse of(SalesFigures figures) {
        return new FiguresReportResponse(
            figures.orders(), figures.foodSales(), figures.total(), figures.deliveryFees(), figures.serviceFees(),
            figures.driverFees(), figures.averageOrder(), figures.refundedOrders(), figures.refundedFoodSales(),
            figures.grossFoodSales());
    }
}
