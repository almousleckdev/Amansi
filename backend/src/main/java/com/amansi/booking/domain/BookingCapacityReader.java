package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public interface BookingCapacityReader {

    Map<Instant, Integer> acceptedGuestsBySlot(
        UUID locationId, Instant from, Instant until, @Nullable UUID excludingBookingId);

    int acceptedGuests(UUID locationId, BookingSlot slot, @Nullable UUID excludingBookingId);
}
