package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;

import java.time.LocalDate;
import java.util.List;

public record BookingAgenda(LocalDate date, int seats, int tables, int waiting, List<LocalDate> bookedDays, List<Booking> bookings) {
}
