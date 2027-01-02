package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.SalesReportsSales;
import java.util.List;

public record SalesResponse(
    String currency, PeriodReportResponse period, FiguresReportResponse current, FiguresReportResponse previous,
    ChannelSalesResponse delivery, ChannelSalesResponse table, List<DayReportResponse> daily, List<ProductReportResponse> topProducts,
    List<HourReportResponse> hourly, List<LocationReportResponse> locations) {

    public static SalesResponse of(SalesReportsSales sales) {
        return new SalesResponse(
            CURRENCY, PeriodReportResponse.of(sales.period()), FiguresReportResponse.of(sales.current()), FiguresReportResponse.of(sales.previous()),
            ChannelSalesResponse.of(sales.delivery()), ChannelSalesResponse.of(sales.table()),
            DayReportResponse.of(sales.daily()), ProductReportResponse.of(sales.topProducts()), HourReportResponse.of(sales.hourly()),
            LocationReportResponse.of(sales.locations()));
    }
}
