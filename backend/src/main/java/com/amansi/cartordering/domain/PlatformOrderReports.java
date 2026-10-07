package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.cartordering.domain.BalancePage;
import com.amansi.cartordering.domain.BusinessSales;
import com.amansi.sharedkernel.PageRequest;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface PlatformOrderReports extends OrderReportRepository {

    List<BusinessSales> businesses(ReportPeriod period, int limit);

    long activeBusinesses(ReportPeriod period);

    Map<OrderStatus, Long> pipeline();

    BalancePage balances(PageRequest pageRequest);

    Optional<BusinessPayoutDetail> payoutDetail(UUID businessId);

    PayoutOrderPage payoutOrders(UUID businessId, PageRequest pageRequest);
}
