package com.amansi.cartordering.interfaces;

import com.amansi.sharedkernel.ReportPeriod;
import java.time.LocalDate;

public record PeriodReportResponse(LocalDate from, LocalDate to, long days) {

    static PeriodReportResponse of(ReportPeriod period) {
        return new PeriodReportResponse(period.from(), period.to(), period.days());
    }
}
