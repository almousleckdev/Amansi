package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.ChannelSales;
import com.amansi.cartordering.domain.OrderKind;
import com.amansi.cartordering.domain.TenantOrderReports;
import com.amansi.cartordering.domain.TenantSalesReports;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
public class VendorReportService {

    private static final int TOP_PRODUCTS = 8;
    private static final Instant BEGINNING = Instant.EPOCH;

    private final TenantSalesReports sales;
    private final TenantOrderReports balance;

    public VendorReportService(TenantSalesReports sales, TenantOrderReports balance) {
        this.sales = sales;
        this.balance = balance;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public SalesReportsSales sales(ReportPeriod period) {
        var previous = period.previous();
        var byKind = sales.byKind(period);
        return new SalesReportsSales(
            period, sales.figures(period.start(), period.endExclusive()),
            sales.figures(previous.start(), previous.endExclusive()),
            byKind.getOrDefault(OrderKind.DELIVERY, ChannelSales.NONE), byKind.getOrDefault(OrderKind.TABLE, ChannelSales.NONE),
            sales.daily(period), sales.topProducts(period, TOP_PRODUCTS), sales.hourly(period), sales.locations(period));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public SalesReportsCustomers customers(ReportPeriod period) {
        var previous = period.previous();
        return new SalesReportsCustomers(
            period, sales.customers(period), sales.customers(previous),
            sales.figures(period.start(), period.endExclusive()).orders(),
            sales.figures(previous.start(), previous.endExclusive()).orders(),
            sales.dailyCustomers(period), sales.frequency(period));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public SalesReportsEarnings earnings(ReportPeriod period, Instant now) {
        var previous = period.previous();
        return new SalesReportsEarnings(
            period, balance.figures(period.start(), period.endExclusive()),
            balance.figures(previous.start(), previous.endExclusive()), balance.figures(BEGINNING, now.plusSeconds(1)),
            balance.daily(period), balance.locations(period));
    }
}
