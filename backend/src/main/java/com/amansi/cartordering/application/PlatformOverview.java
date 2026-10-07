package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.BusinessSales;
import com.amansi.cartordering.domain.CustomerFigures;
import com.amansi.cartordering.domain.DailyPoint;
import com.amansi.cartordering.domain.SalesFigures;
import com.amansi.cartordering.domain.OrderStatus;
import com.amansi.sharedkernel.ReportPeriod;
import java.util.List;
import java.util.Map;

public record PlatformOverview(
    ReportPeriod period, SalesFigures current, SalesFigures previous, CustomerFigures customers,
    CustomerFigures previousCustomers, long activeBusinesses, long previousActiveBusinesses,
    List<DailyPoint> daily, List<BusinessSales> topBusinesses, Map<OrderStatus, Long> pipeline) {
}
