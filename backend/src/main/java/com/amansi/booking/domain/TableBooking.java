package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public record TableBooking(UUID id, Instant startsAt, int partySize) {
}
