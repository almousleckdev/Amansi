package com.amansi.booking.application;

import com.amansi.booking.domain.BookingStatus;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingStatusChanged(
    UUID customerId, String businessName, String locationName, Instant startsAt, BookingStatus status, @Nullable String reason) {
}
