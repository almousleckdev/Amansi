package com.amansi.booking.application;

import com.amansi.booking.domain.LapsedParty;
import com.amansi.booking.domain.PartyRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record PartyMoved(
    PartyStep step, UUID partyId, UUID customerId, UUID businessId, String businessName, String locationName,
    Instant startsAt, int partySize, @Nullable String reason) {

    static PartyMoved to(PartyStep step, PartyRequest party) {
        return new PartyMoved(
            step, party.id(), party.customerId(), party.place().businessId(), party.place().businessName(),
            party.place().locationName(), party.startsAt(), party.wish().partySize(), party.reason());
    }

    static PartyMoved to(PartyStep step, LapsedParty party) {
        return new PartyMoved(
            step, party.partyId(), party.customerId(), party.place().businessId(), party.place().businessName(),
            party.place().locationName(), party.startsAt(), party.partySize(), null);
    }
}
