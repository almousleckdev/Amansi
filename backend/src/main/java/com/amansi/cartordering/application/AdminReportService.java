package com.amansi.cartordering.application;

import com.amansi.cartordering.application.SalesReports.Commissions;
import com.amansi.cartordering.application.SalesReports.PlatformOverview;
import com.amansi.cartordering.application.SalesReports.PlatformSales;
import com.amansi.cartordering.domain.OrderReports.BalancePage;
import com.amansi.cartordering.domain.PlatformOrderReports;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;

@Service
public class AdminReportService {

    private static final int TOP_BUSINESSES = 8;
    private static final int TOP_PRODUCTS = 10;
    private static final int COMMISSION_BUSINESSES = 200;
    private static final int SALES_BUSINESSES = 20;

    private final PlatformOrderReports reports;

    public AdminReportService(PlatformOrderReports reports) {
        this.reports = reports;
    }

    @RequiresPermission(Permission.ANALYTICS_READ)
    public PlatformOverview overview(ReportPeriod period) {
        var previous = period.previous();
        return new PlatformOverview(
            period, reports.figures(period.start(), period.endExclusive()),
            reports.figures(previous.start(), previous.endExclusive()), reports.customers(period),
            reports.customers(previous), reports.activeBusinesses(period), reports.activeBusinesses(previous),
            reports.daily(period), reports.businesses(period, TOP_BUSINESSES), reports.pipeline());
    }

    @RequiresPermission(Permission.ANALYTICS_READ)
    public PlatformSales sales(ReportPeriod period) {
        var previous = period.previous();
        return new PlatformSales(
            period, reports.figures(period.start(), period.endExclusive()),
            reports.figures(previous.start(), previous.endExclusive()), reports.daily(period),
            reports.businesses(period, SALES_BUSINESSES), reports.topProducts(period, TOP_PRODUCTS),
            reports.hourly(period));
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public Commissions commissions(ReportPeriod period) {
        var previous = period.previous();
        return new Commissions(
            period, reports.figures(period.start(), period.endExclusive()),
            reports.figures(previous.start(), previous.endExclusive()), reports.daily(period),
            reports.businesses(period, COMMISSION_BUSINESSES));
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public BalancePage balances(PageRequest pageRequest) {
        return reports.balances(pageRequest);
    }
}
