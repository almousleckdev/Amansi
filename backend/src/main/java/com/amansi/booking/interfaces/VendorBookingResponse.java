package com.amansi.booking.interfaces;

import com.amansi.booking.domain.AttendanceAction;
import com.amansi.booking.domain.Booking;
import com.amansi.customeridentity.application.CustomerSummary;
import com.amansi.vendormanagement.application.BookableTable;
import com.fasterxml.jackson.annotation.JsonUnwrapped;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;

public record VendorBookingResponse(
    @JsonUnwrapped BookingResponse booking, Instant endsAt, List<BookedTableResponse> tables,
    @Nullable String attendance, @Nullable Instant attendanceMarkedAt, @Nullable Instant leftAt,
    @Nullable BookingClientResponse customer, boolean addedByRestaurant, List<AttendanceAction> attendanceActions) {

    static VendorBookingResponse from(
            Booking booking, List<BookableTable> tables, @Nullable CustomerSummary customer, int earlierVisits,
            List<AttendanceAction> actions) {
        var outcome = booking.outcome();
        return new VendorBookingResponse(
            BookingResponse.from(booking), booking.endsAt(), tables.stream().map(BookedTableResponse::from).toList(),
            outcome == null ? null : outcome.attendance().name(), outcome == null ? null : outcome.markedAt(),
            outcome == null ? null : outcome.leftAt(),
            clientOf(booking, customer, earlierVisits), booking.guest() != null, actions);
    }

    private static @Nullable BookingClientResponse clientOf(
            Booking booking, @Nullable CustomerSummary customer, int earlierVisits) {
        var guest = booking.guest();
        if (guest != null) {
            return new BookingClientResponse(guest.name(), null, 0);
        }
        return customer == null ? null : BookingClientResponse.from(customer, earlierVisits);
    }
}
