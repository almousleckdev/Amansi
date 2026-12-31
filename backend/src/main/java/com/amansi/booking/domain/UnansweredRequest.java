package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public record UnansweredRequest(
    UUID customerId, UUID businessId, String businessName, String locationName, Instant startsAt, int partySize) {
}
