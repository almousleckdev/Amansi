package com.amansi.booking.interfaces;

import org.jspecify.annotations.Nullable;

public record BookingArrivalResponse(String outcome, @Nullable CustomerBookingResponse booking) {
}
