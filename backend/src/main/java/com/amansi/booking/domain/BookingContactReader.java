package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface BookingContactReader {

    Optional<BookingContact> find(UUID bookingId, Instant now);

    Optional<BookingContact> nextOpenBetween(UUID customerId, UUID businessId, Instant now);
}
