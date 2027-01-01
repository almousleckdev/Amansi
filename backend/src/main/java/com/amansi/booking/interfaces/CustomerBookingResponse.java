package com.amansi.booking.interfaces;

import com.amansi.booking.domain.Booking;
import com.amansi.vendormanagement.application.BookableTable;
import com.fasterxml.jackson.annotation.JsonUnwrapped;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;

public record CustomerBookingResponse(
    @JsonUnwrapped BookingResponse booking, Instant endsAt, List<BookedTableResponse> tables,
    @Nullable Instant tableChangedAt) {

    static CustomerBookingResponse from(Booking booking, List<BookableTable> tables, @Nullable Instant tableChangedAt) {
        return new CustomerBookingResponse(
            BookingResponse.from(booking), booking.endsAt(), tables.stream().map(BookedTableResponse::from).toList(),
            tableChangedAt);
    }
}
