package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.BusinessSales;
import com.amansi.cartordering.domain.DailyPoint;
import com.amansi.cartordering.domain.SalesFigures;
import com.amansi.sharedkernel.ReportPeriod;
import java.util.List;

public record SalesReportsCommissions(
    ReportPeriod period, SalesFigures current, SalesFigures previous, List<DailyPoint> daily,
    List<BusinessSales> businesses) {
}
