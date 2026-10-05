package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.cartordering.domain.OrderReports.BalancePage;
import com.amansi.cartordering.domain.OrderReports.BusinessSales;
import com.amansi.sharedkernel.PageRequest;

import java.util.List;
import java.util.Map;

public interface PlatformOrderReports extends OrderReportRepository {

    List<BusinessSales> businesses(ReportPeriod period, int limit);

    long activeBusinesses(ReportPeriod period);

    Map<OrderStatus, Long> pipeline();

    BalancePage balances(PageRequest pageRequest);
}
