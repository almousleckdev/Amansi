package com.amansi.cartordering.domain;

public record SalesFigures(
    long orders, long foodSales, long total, long deliveryFees, long serviceFees, long driverFees,
    long refundedOrders, long refundedFoodSales) {

    public static final SalesFigures NONE = new SalesFigures(0, 0, 0, 0, 0, 0, 0, 0);

    public long averageOrder() {
        return orders == 0 ? 0 : Math.round((double) foodSales / orders);
    }

    public long grossFoodSales() {
        return foodSales + refundedFoodSales;
    }
}
