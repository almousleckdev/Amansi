package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.PlatformOverview;
import com.amansi.cartordering.domain.OrderStatus;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public record OverviewResponse(
    String currency, PeriodReportResponse period, FiguresReportResponse current, FiguresReportResponse previous, CustomerCounts customers,
    CustomerCounts previousCustomers, long activeBusinesses, long previousActiveBusinesses, List<DayReportResponse> daily,
    List<BusinessReportResponse> topBusinesses, Map<String, Long> pipeline) {

    public static OverviewResponse of(PlatformOverview overview) {
        var pipeline = new LinkedHashMap<String, Long>();
        for (var status : List.of(
            OrderStatus.PENDING_PAYMENT, OrderStatus.PLACED, OrderStatus.ACCEPTED, OrderStatus.PREPARING,
            OrderStatus.READY_FOR_PICKUP)) {
            pipeline.put(status.name(), overview.pipeline().getOrDefault(status, 0L));
        }
        return new OverviewResponse(
            CURRENCY, PeriodReportResponse.of(overview.period()), FiguresReportResponse.of(overview.current()),
            FiguresReportResponse.of(overview.previous()), CustomerCounts.of(overview.customers()),
            CustomerCounts.of(overview.previousCustomers()), overview.activeBusinesses(),
            overview.previousActiveBusinesses(), DayReportResponse.of(overview.daily()), BusinessReportResponse.of(overview.topBusinesses()),
            pipeline);
    }
}
