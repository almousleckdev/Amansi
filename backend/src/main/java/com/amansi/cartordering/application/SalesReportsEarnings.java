package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.DailyPoint;
import com.amansi.cartordering.domain.LocationSales;
import com.amansi.cartordering.domain.SalesFigures;
import com.amansi.sharedkernel.ReportPeriod;
import java.util.List;

public record SalesReportsEarnings(
    ReportPeriod period, SalesFigures current, SalesFigures previous, SalesFigures lifetime,
    List<DailyPoint> daily, List<LocationSales> locations) {
}
