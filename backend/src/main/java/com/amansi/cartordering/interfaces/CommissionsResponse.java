package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.application.SalesReportsCommissions;
import java.util.List;

public record CommissionsResponse(
    String currency, PeriodReportResponse period, FiguresReportResponse current, FiguresReportResponse previous, List<DayReportResponse> daily,
    List<BusinessReportResponse> businesses) {

    public static CommissionsResponse of(SalesReportsCommissions commissions) {
        return new CommissionsResponse(
            CURRENCY, PeriodReportResponse.of(commissions.period()), FiguresReportResponse.of(commissions.current()),
            FiguresReportResponse.of(commissions.previous()), DayReportResponse.of(commissions.daily()), BusinessReportResponse.of(commissions.businesses()));
    }
}
