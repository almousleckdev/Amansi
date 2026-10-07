package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.SalesReportsCustomers;
import java.util.List;

public record CustomersResponse(
    String currency, PeriodReportResponse period, CustomerCounts current, CustomerCounts previous, long orders,
    long previousOrders, double ordersPerCustomer, double previousOrdersPerCustomer, List<CustomerDay> daily,
    List<FrequencyReportResponse> frequency) {

    public static CustomersResponse of(SalesReportsCustomers customers) {
        return new CustomersResponse(
            CURRENCY, PeriodReportResponse.of(customers.period()), CustomerCounts.of(customers.current()),
            CustomerCounts.of(customers.previous()), customers.orders(), customers.previousOrders(),
            customers.ordersPerCustomer(), customers.previousOrdersPerCustomer(),
            CustomerDay.of(customers.daily()), FrequencyReportResponse.of(customers.frequency()));
    }
}
