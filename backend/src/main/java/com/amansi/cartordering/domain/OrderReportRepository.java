package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.cartordering.domain.OrderReports.CustomerFigures;
import com.amansi.cartordering.domain.OrderReports.DailyCustomers;
import com.amansi.cartordering.domain.OrderReports.DailyPoint;
import com.amansi.cartordering.domain.OrderReports.FrequencyBucket;
import com.amansi.cartordering.domain.OrderReports.HourlyCell;
import com.amansi.cartordering.domain.OrderReports.LocationSales;
import com.amansi.cartordering.domain.OrderReports.ProductSales;
import com.amansi.cartordering.domain.OrderReports.SalesFigures;

import java.time.Instant;
import java.util.List;

public interface OrderReportRepository {

    SalesFigures figures(Instant start, Instant endExclusive);

    List<DailyPoint> daily(ReportPeriod period);

    List<ProductSales> topProducts(ReportPeriod period, int limit);

    List<HourlyCell> hourly(ReportPeriod period);

    List<LocationSales> locations(ReportPeriod period);

    CustomerFigures customers(ReportPeriod period);

    List<DailyCustomers> dailyCustomers(ReportPeriod period);

    List<FrequencyBucket> frequency(ReportPeriod period);
}
