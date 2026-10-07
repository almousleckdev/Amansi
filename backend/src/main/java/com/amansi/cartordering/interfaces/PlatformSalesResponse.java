package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.PlatformSales;
import java.util.List;

public record PlatformSalesResponse(
    String currency, PeriodReportResponse period, FiguresReportResponse current, FiguresReportResponse previous, List<DayReportResponse> daily, List<BusinessReportResponse> businesses,
    List<ProductReportResponse> topProducts, List<HourReportResponse> hourly) {

    public static PlatformSalesResponse of(PlatformSales sales) {
        return new PlatformSalesResponse(
            CURRENCY, PeriodReportResponse.of(sales.period()), FiguresReportResponse.of(sales.current()), FiguresReportResponse.of(sales.previous()),
            DayReportResponse.of(sales.daily()), BusinessReportResponse.of(sales.businesses()), ProductReportResponse.of(sales.topProducts()),
            HourReportResponse.of(sales.hourly()));
    }
}
