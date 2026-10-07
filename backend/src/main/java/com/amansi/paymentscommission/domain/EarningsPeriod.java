package com.amansi.paymentscommission.domain;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.ZoneOffset;
import java.time.temporal.TemporalAdjusters;

public enum EarningsPeriod {
    TODAY,
    WEEK,
    MONTH;

    public Instant startAt(Instant now) {
        var today = now.atZone(ZoneOffset.UTC).toLocalDate();
        var first = switch (this) {
            case TODAY -> today;
            case WEEK -> today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
            case MONTH -> today.withDayOfMonth(1);
        };
        return first.atStartOfDay().toInstant(ZoneOffset.UTC);
    }
}
