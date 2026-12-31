package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public record DaySummary(UUID businessId, String locationName, int bookings, int guests, Instant firstStartsAt) {
}
