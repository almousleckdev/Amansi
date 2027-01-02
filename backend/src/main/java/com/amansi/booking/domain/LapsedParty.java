package com.amansi.booking.domain;

import java.time.Instant;
import java.util.UUID;

public record LapsedParty(
    UUID partyId, UUID customerId, PartyPlace place, Instant startsAt, int partySize, boolean answered) {
}
