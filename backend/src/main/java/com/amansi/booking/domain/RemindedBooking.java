package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RemindedBooking(
    UUID id, @Nullable UUID customerId, UUID businessId, String businessName, String locationName, Instant startsAt,
    int partySize) {
}
