package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public interface BookingCapacityReader {

    Map<Instant, Integer> acceptedGuestsBySlot(UUID locationId, Instant from, Instant until);

    int acceptedGuests(UUID locationId, BookingSlot slot);
}
