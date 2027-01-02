package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingExtra;
import com.amansi.booking.domain.Occasion;
import com.amansi.booking.domain.PartyPlace;
import com.amansi.booking.domain.PartyProposal;
import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyStatus;
import com.amansi.booking.domain.PartyWish;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.RowMapper;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

record PartyRow(
    UUID id, UUID customerId, PartyPlace place, Instant startsAt, int partySize, Occasion occasion,
    @Nullable String message, PhoneNumber contactPhone, PartyStatus status, @Nullable String reason, Instant closesAt,
    @Nullable UUID proposalId, @Nullable Instant proposedStartsAt, @Nullable String included,
    @Nullable Money pricePerPerson, boolean wholeAddress, @Nullable UUID bookingId, Instant createdAt, Instant updatedAt) {

    static final RowMapper<PartyRow> MAPPER = (rs, row) -> {
        var proposed = rs.getTimestamp("proposed_starts_at");
        var currency = rs.getString("currency");
        return new PartyRow(
            rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class),
            new PartyPlace(
                rs.getObject("business_id", UUID.class), rs.getObject("location_id", UUID.class),
                rs.getString("business_display_name"), rs.getString("location_name")),
            rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size"), Occasion.valueOf(rs.getString("occasion")),
            rs.getString("message"), PhoneNumber.of(rs.getString("contact_phone")), PartyStatus.valueOf(rs.getString("status")),
            rs.getString("reason"), rs.getTimestamp("closes_at").toInstant(), rs.getObject("proposal_id", UUID.class),
            proposed == null ? null : proposed.toInstant(), rs.getString("included"),
            currency == null ? null : Money.of(rs.getLong("price_per_person_minor_units"), CurrencyCode.valueOf(currency)),
            rs.getBoolean("whole_address"), rs.getObject("booking_id", UUID.class),
            rs.getTimestamp("created_at").toInstant(), rs.getTimestamp("updated_at").toInstant());
    };

    PartyRequest toParty(List<BookingExtra> extras, Set<UUID> tables) {
        return new PartyRequest(
            id, customerId, place, new PartyWish(startsAt, partySize, occasion, message, contactPhone, extras), status,
            reason, proposalOf(tables), closesAt, bookingId, createdAt, updatedAt);
    }

    private @Nullable PartyProposal proposalOf(Set<UUID> tables) {
        if (proposalId == null || proposedStartsAt == null || included == null) {
            return null;
        }
        return new PartyProposal(proposalId, proposedStartsAt, included, pricePerPerson, wholeAddress, tables);
    }
}
