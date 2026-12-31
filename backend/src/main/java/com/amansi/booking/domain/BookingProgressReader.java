package com.amansi.booking.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface BookingProgressReader {

    Optional<BookingProgressFacts> find(UUID bookingId);

    List<UUID> acceptedOf(UUID customerId, Instant startsAfter, Instant startsUpTo);
}
