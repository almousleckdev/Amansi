package com.amansi.booking.interfaces;

import com.amansi.booking.domain.PartyRequest;
import com.amansi.vendormanagement.application.BookableTable;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PartyProposalResponse(
    UUID id, Instant startsAt, String included, @Nullable BookingPriceResponse pricePerPerson, boolean wholeAddress,
    List<BookedTableResponse> tables, Instant validUntil) {

    static @Nullable PartyProposalResponse of(PartyRequest party, List<BookableTable> tables) {
        var proposal = party.proposal();
        if (proposal == null) {
            return null;
        }
        var price = proposal.pricePerPerson();
        return new PartyProposalResponse(
            proposal.id(), proposal.startsAt(), proposal.included(), price == null ? null : BookingPriceResponse.of(price),
            proposal.wholeAddress(), tables.stream().map(BookedTableResponse::from).toList(), party.closesAt());
    }
}
