package com.amansi.booking.interfaces;

import com.amansi.booking.domain.PartyRequest;
import com.amansi.vendormanagement.application.BookableTable;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PartyResponse(
    UUID id, UUID businessId, UUID locationId, String locationName, String businessDisplayName, Instant startsAt, int partySize,
    String occasion, @Nullable String message, String contactPhone, List<BookingExtraResponse> extras, String status,
    @Nullable String reason, @Nullable PartyProposalResponse proposal, Instant closesAt, @Nullable UUID bookingId,
    Instant createdAt) {

    static PartyResponse from(PartyRequest party, List<BookableTable> tables) {
        var place = party.place();
        var wish = party.wish();
        return new PartyResponse(
            party.id(), place.businessId(), place.locationId(), place.locationName(), place.businessName(), wish.startsAt(), wish.partySize(),
            wish.occasion().name(), wish.message(), wish.contactPhone().value(), BookingExtraResponse.listOf(wish.extras()),
            party.status().name(), party.reason(), PartyProposalResponse.of(party, tables), party.closesAt(),
            party.bookingId(), party.createdAt());
    }
}
