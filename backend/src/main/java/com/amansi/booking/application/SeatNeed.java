package com.amansi.booking.application;

import com.amansi.booking.domain.Booking;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

record SeatNeed(UUID locationId, Instant startsAt, Instant endsAt, int partySize, @Nullable UUID bookingId) {

    static SeatNeed of(Booking booking) {
        return new SeatNeed(
            booking.locationId(), booking.startsAt(), booking.endsAt(), booking.partySize(), booking.id());
    }
}
