package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import org.jspecify.annotations.Nullable;

public record BookingArrival(BookingArrivalOutcome outcome, @Nullable Booking booking) {

    static final BookingArrival NOT_EXPECTED = new BookingArrival(BookingArrivalOutcome.NOT_EXPECTED, null);
}
