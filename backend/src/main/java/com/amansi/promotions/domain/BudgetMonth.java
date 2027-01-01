package com.amansi.promotions.domain;

import java.time.Instant;
import java.time.YearMonth;
import java.time.ZoneId;

public record BudgetMonth(YearMonth month, Instant from, Instant until) {

    public static BudgetMonth at(Instant now, ZoneId zone) {
        var month = YearMonth.from(now.atZone(zone));
        return new BudgetMonth(
            month, month.atDay(1).atStartOfDay(zone).toInstant(), month.plusMonths(1).atDay(1).atStartOfDay(zone).toInstant());
    }
}
