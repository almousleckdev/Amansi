package com.amansi.cartordering.application;

import com.amansi.cartordering.application.SalesReports.Customers;
import com.amansi.cartordering.application.SalesReports.Earnings;
import com.amansi.cartordering.application.SalesReports.Sales;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.cartordering.domain.TenantOrderReports;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
public class VendorReportService {

    private static final int TOP_PRODUCTS = 8;
    private static final Instant BEGINNING = Instant.EPOCH;

    private final TenantOrderReports reports;

    public VendorReportService(TenantOrderReports reports) {
        this.reports = reports;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public Sales sales(ReportPeriod period) {
        var previous = period.previous();
        return new Sales(
            period, reports.figures(period.start(), period.endExclusive()),
            reports.figures(previous.start(), previous.endExclusive()), reports.daily(period),
            reports.topProducts(period, TOP_PRODUCTS), reports.hourly(period), reports.locations(period));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public Customers customers(ReportPeriod period) {
        var previous = period.previous();
        return new Customers(
            period, reports.customers(period), reports.customers(previous),
            reports.figures(period.start(), period.endExclusive()).orders(),
            reports.figures(previous.start(), previous.endExclusive()).orders(),
            reports.dailyCustomers(period), reports.frequency(period));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.FINANCE_READ)
    public Earnings earnings(ReportPeriod period, Instant now) {
        var previous = period.previous();
        return new Earnings(
            period, reports.figures(period.start(), period.endExclusive()),
            reports.figures(previous.start(), previous.endExclusive()), reports.figures(BEGINNING, now.plusSeconds(1)),
            reports.daily(period), reports.locations(period));
    }
}
