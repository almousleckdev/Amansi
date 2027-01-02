package com.amansi.booking.application;

import com.amansi.booking.domain.BookingReportReader;
import com.amansi.booking.domain.PeakOfDay;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.ReportPeriod;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
public class BookingReportService {

    private final BookingReportReader bookings;
    private final BookingLocationQueryService locations;

    BookingReportService(BookingReportReader bookings, BookingLocationQueryService locations) {
        this.bookings = bookings;
        this.locations = locations;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.BOOKING_READ)
    public BookingReport of(ReportPeriod period) {
        return new BookingReport(
            period, bookings.outcomes(period), bookings.outcomes(period.previous()), bookings.peopleByWeekday(period),
            roomFilled(bookings.peaks(period)));
    }

    private @Nullable Integer roomFilled(List<PeakOfDay> peaks) {
        var seats = peaks.stream().map(PeakOfDay::locationId).distinct()
            .collect(Collectors.toMap(Function.identity(), id -> locations.seatingOfOwnLocation(id).seatsInUse()));
        var filled = peaks.stream()
            .filter(peak -> seats.getOrDefault(peak.locationId(), 0) > 0)
            .mapToDouble(peak -> Math.min(1, (double) peak.people() / seats.get(peak.locationId())))
            .average();
        return filled.isPresent() ? (int) Math.round(filled.getAsDouble() * 100) : null;
    }
}
