package com.amansi.booking.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingDaySummary(UUID businessId, String locationName, int bookings, int guests, Instant firstStartsAt) {
}
