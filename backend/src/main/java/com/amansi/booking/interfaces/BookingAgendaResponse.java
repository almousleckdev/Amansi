package com.amansi.booking.interfaces;

import java.time.LocalDate;
import java.util.List;

public record BookingAgendaResponse(
    LocalDate date, int seats, int tables, List<LocalDate> bookedDays, List<VendorBookingResponse> bookings) {
}
