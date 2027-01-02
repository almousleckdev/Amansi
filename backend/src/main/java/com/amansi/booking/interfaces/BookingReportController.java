package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingReportService;
import com.amansi.sharedkernel.ReportPeriod;
import org.jspecify.annotations.Nullable;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.Clock;
import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/vendor/analytics/bookings")
public class BookingReportController {

    private final BookingReportService reports;
    private final Clock clock;

    BookingReportController(BookingReportService reports, Clock clock) {
        this.reports = reports;
        this.clock = clock;
    }

    @GetMapping
    public BookingReportResponse of(
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) @Nullable LocalDate to) {
        return BookingReportResponse.of(reports.of(ReportPeriod.of(from, to, clock)));
    }
}
