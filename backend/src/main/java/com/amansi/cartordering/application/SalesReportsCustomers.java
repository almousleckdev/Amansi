package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.CustomerFigures;
import com.amansi.cartordering.domain.DailyCustomers;
import com.amansi.cartordering.domain.FrequencyBucket;
import com.amansi.sharedkernel.ReportPeriod;
import java.util.List;

public record SalesReportsCustomers(
    ReportPeriod period, CustomerFigures current, CustomerFigures previous, long orders, long previousOrders,
    List<DailyCustomers> daily, List<FrequencyBucket> frequency) {

    public double ordersPerCustomer() {
        return current.unique() == 0 ? 0 : (double) orders / current.unique();
    }

    public double previousOrdersPerCustomer() {
        return previous.unique() == 0 ? 0 : (double) previousOrders / previous.unique();
    }
}
