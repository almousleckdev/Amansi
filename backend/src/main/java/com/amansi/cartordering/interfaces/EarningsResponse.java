package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.SalesReportsEarnings;
import java.util.List;

public record EarningsResponse(
    String currency, PeriodReportResponse period, FiguresReportResponse current, FiguresReportResponse previous, FiguresReportResponse lifetime, List<DayReportResponse> daily,
    List<LocationReportResponse> locations) {

    public static EarningsResponse of(SalesReportsEarnings earnings) {
        return new EarningsResponse(
            CURRENCY, PeriodReportResponse.of(earnings.period()), FiguresReportResponse.of(earnings.current()),
            FiguresReportResponse.of(earnings.previous()), FiguresReportResponse.of(earnings.lifetime()), DayReportResponse.of(earnings.daily()),
            LocationReportResponse.of(earnings.locations()));
    }
}
