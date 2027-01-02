package com.amansi.booking.application;

import com.amansi.booking.domain.BookingOutcomes;
import com.amansi.sharedkernel.ReportPeriod;
import org.jspecify.annotations.Nullable;

import java.time.DayOfWeek;
import java.util.Map;

public record BookingReport(
    ReportPeriod period, BookingOutcomes current, BookingOutcomes previous, Map<DayOfWeek, Long> peopleByWeekday,
    @Nullable Integer roomFilledPercent) {
}
