package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public interface BookingCapacityReader {

    SeatOccupancy occupancyBetween(UUID locationId, Instant from, Instant until, @Nullable UUID excludingBookingId);
}
