package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public record BookingProgressFacts(
    UUID customerId, String businessName, Instant startsAt, int partySize, boolean expected) {

    public BookingProgressPhase phaseAt(Instant now) {
        return expected ? BookingProgressPhase.at(now, startsAt) : BookingProgressPhase.CLOSED;
    }
}
