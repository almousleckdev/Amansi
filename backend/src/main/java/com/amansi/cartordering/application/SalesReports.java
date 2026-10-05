package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderReports.BusinessSales;
import com.amansi.cartordering.domain.OrderReports.CustomerFigures;
import com.amansi.cartordering.domain.OrderReports.DailyCustomers;
import com.amansi.cartordering.domain.OrderReports.DailyPoint;
import com.amansi.cartordering.domain.OrderReports.FrequencyBucket;
import com.amansi.cartordering.domain.OrderReports.HourlyCell;
import com.amansi.cartordering.domain.OrderReports.LocationSales;
import com.amansi.cartordering.domain.OrderReports.ProductSales;
import com.amansi.cartordering.domain.OrderReports.SalesFigures;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.ReportPeriod;

import java.util.List;
import java.util.Map;

public final class SalesReports {

    private SalesReports() {
    }

    public record Sales(
        ReportPeriod period, SalesFigures current, SalesFigures previous, List<DailyPoint> daily,
        List<ProductSales> topProducts, List<HourlyCell> hourly, List<LocationSales> locations) {
    }

    public record Customers(
        ReportPeriod period, CustomerFigures current, CustomerFigures previous, long orders, long previousOrders,
        List<DailyCustomers> daily, List<FrequencyBucket> frequency) {

        public double ordersPerCustomer() {
            return current.unique() == 0 ? 0 : (double) orders / current.unique();
        }

        public double previousOrdersPerCustomer() {
            return previous.unique() == 0 ? 0 : (double) previousOrders / previous.unique();
        }
    }

    public record Earnings(
        ReportPeriod period, SalesFigures current, SalesFigures previous, SalesFigures lifetime,
        List<DailyPoint> daily, List<LocationSales> locations) {
    }

    public record PlatformOverview(
        ReportPeriod period, SalesFigures current, SalesFigures previous, CustomerFigures customers,
        CustomerFigures previousCustomers, long activeBusinesses, long previousActiveBusinesses,
        List<DailyPoint> daily, List<BusinessSales> topBusinesses, Map<OrderStatus, Long> pipeline) {
    }

    public record PlatformSales(
        ReportPeriod period, SalesFigures current, SalesFigures previous, List<DailyPoint> daily,
        List<BusinessSales> businesses, List<ProductSales> topProducts, List<HourlyCell> hourly) {
    }

    public record Commissions(
        ReportPeriod period, SalesFigures current, SalesFigures previous, List<DailyPoint> daily,
        List<BusinessSales> businesses) {
    }
}
