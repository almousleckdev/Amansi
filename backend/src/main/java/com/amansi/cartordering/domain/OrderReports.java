package com.amansi.cartordering.domain;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public final class OrderReports {

    private OrderReports() {
    }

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

    public record DailyPoint(
        LocalDate date, long orders, long foodSales, long total, long refundedFoodSales, long deliveryFees,
        long serviceFees, long driverFees) {
    }

    public record ProductSales(String name, long quantity, long foodSales) {
    }

    public record HourlyCell(int weekday, int hour, long orders) {
    }

    public record LocationSales(UUID id, String name, long orders, long foodSales) {
    }

    public record CustomerFigures(long unique, long newCustomers) {

        public long returning() {
            return unique - newCustomers;
        }
    }

    public record DailyCustomers(LocalDate date, long newCustomers, long returningCustomers) {
    }

    public record FrequencyBucket(String label, long customers) {
    }

    public record BusinessSales(
        UUID id, String name, long orders, long foodSales, long serviceFees, long driverFees, long total) {
    }

    public record BusinessBalance(
        UUID id, String name, long orders, long grossFoodSales, long refundedFoodSales, Instant lastSaleAt) {

        public long awaitingPayout() {
            return grossFoodSales - refundedFoodSales;
        }
    }

    public record BalancePage(List<BusinessBalance> items, int page, int size, long total, long awaitingPayoutTotal) {
    }
}
