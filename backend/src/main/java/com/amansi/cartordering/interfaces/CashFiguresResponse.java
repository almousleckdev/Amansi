package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.CashFigures;
import com.amansi.sharedkernel.ReportPeriod;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

public record CashFiguresResponse(
    String currency, PeriodReportResponse period, long collections, long collected, long reversed, long kept,
    long visitsLeftUnpaid, long leftUnpaid) {

    static CashFiguresResponse of(ReportPeriod period, CashFigures figures) {
        return new CashFiguresResponse(
            CURRENCY, PeriodReportResponse.of(period), figures.collections(), figures.collected(), figures.reversed(),
            figures.kept(), figures.visitsLeftUnpaid(), figures.leftUnpaid());
    }
}
