package com.amansi.booking.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@NamedInterface
public record BookingTableChanged(
    UUID changeId, UUID bookingId, UUID customerId, UUID businessId, UUID staffAccountId, String businessName,
    String locationName, Instant startsAt, List<Integer> tables, @Nullable String word) {
}
