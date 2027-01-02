package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingReport;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.util.List;

public record BookingReportResponse(
    LocalDate from, LocalDate to, BookingOutcomesResponse current, BookingOutcomesResponse previous,
    List<WeekdayPeopleResponse> weekdays, @Nullable Integer roomFilledPercent) {

    static BookingReportResponse of(BookingReport report) {
        return new BookingReportResponse(
            report.period().from(), report.period().to(), BookingOutcomesResponse.of(report.current()),
            BookingOutcomesResponse.of(report.previous()),
            report.peopleByWeekday().entrySet().stream()
                .map(day -> new WeekdayPeopleResponse(day.getKey().getValue(), day.getValue())).toList(),
            report.roomFilledPercent());
    }
}
