package com.amansi.booking.application;

import com.amansi.booking.domain.BookingReminder;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record BookingReminderDue(
    BookingReminder reminder, UUID bookingId, @Nullable UUID customerId, UUID businessId, String businessName,
    String locationName, Instant startsAt, int partySize) {
}
