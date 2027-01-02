package com.amansi.booking.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.ZoneId;
import java.util.Map;
import java.util.UUID;

public record PartyRequest(
    UUID id, UUID customerId, PartyPlace place, PartyWish wish, PartyStatus status, @Nullable String reason,
    @Nullable PartyProposal proposal, Instant closesAt, @Nullable UUID bookingId, Instant createdAt, Instant updatedAt) {

    public static PartyRequest ask(UUID customerId, PartyPlace place, PartyWish wish, Instant now, ZoneId zone) {
        return new PartyRequest(
            UUID.randomUUID(), customerId, place, wish, PartyStatus.WAITING, null, null,
            PartyRule.closesAt(now, wish.startsAt(), zone), null, now, now);
    }

    public PartyRequest proposed(PartyProposal offer, Instant now, ZoneId zone) {
        requireOpen(now);
        return new PartyRequest(
            id, customerId, place, wish, PartyStatus.PROPOSED, null, offer, PartyRule.closesAt(now, offer.startsAt(), zone),
            null, createdAt, now);
    }

    public PartyRequest declined(String why, Instant now) {
        requireOpen(now);
        var stated = why.strip();
        if (stated.isEmpty() || stated.length() > Booking.MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + Booking.MAX_REASON_LENGTH + " characters");
        }
        return closed(PartyStatus.DECLINED, stated, null, now);
    }

    public PartyRequest cancelled(Instant now) {
        if (!status.isOpen()) {
            throw noLongerOpen();
        }
        return closed(PartyStatus.CANCELLED, null, null, now);
    }

    public PartyRequest accepted(UUID madeBookingId, Instant now) {
        return closed(PartyStatus.ACCEPTED, null, madeBookingId, now);
    }

    public PartyProposal requireProposal(UUID proposalId, Instant now) {
        requireOpen(now);
        if (proposal == null || !proposal.id().equals(proposalId)) {
            throw new ConflictException("the restaurant changed its proposal", "PARTY_PROPOSAL_CHANGED", Map.of());
        }
        return proposal;
    }

    public Instant startsAt() {
        return proposal == null ? wish.startsAt() : proposal.startsAt();
    }

    private PartyRequest closed(PartyStatus end, @Nullable String why, @Nullable UUID booking, Instant now) {
        return new PartyRequest(
            id, customerId, place, wish, end, why, proposal, closesAt, booking, createdAt, now);
    }

    private void requireOpen(Instant now) {
        if (!status.isOpen() || !now.isBefore(closesAt)) {
            throw noLongerOpen();
        }
    }

    private static ConflictException noLongerOpen() {
        return new ConflictException("this request is no longer open", "PARTY_NO_LONGER_OPEN", Map.of());
    }
}
