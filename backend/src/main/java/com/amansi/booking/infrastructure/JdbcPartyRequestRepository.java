package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.PartyRequest;
import com.amansi.booking.domain.PartyRequestRepository;
import com.amansi.booking.domain.PartyStatus;
import com.amansi.booking.domain.PartyView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcPartyRequestRepository implements PartyRequestRepository {

    private static final String OPEN = "status in ('WAITING', 'PROPOSED')";

    private final JdbcTemplate jdbc;
    private final ChosenExtraRows extras;
    private final PartyTableRows tables;

    JdbcPartyRequestRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.extras = ChosenExtraRows.ofParties(jdbc);
        this.tables = new PartyTableRows(jdbc);
    }

    @Override
    public void lockCustomer(UUID customerId) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class, "party-request:" + customerId);
    }

    @Override
    public int countOpen() {
        return Objects.requireNonNull(
            jdbc.queryForObject("select count(*) from booking.party_request where " + OPEN, Integer.class));
    }

    @Override
    public void insert(PartyRequest party) {
        var place = party.place();
        var wish = party.wish();
        jdbc.update(
            """
            insert into booking.party_request
                (id, customer_id, business_id, location_id, business_display_name, location_name, starts_at, party_size,
                 occasion, message, contact_phone, status, closes_at, created_at, updated_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            party.id(), party.customerId(), place.businessId(), place.locationId(), place.businessName(), place.locationName(),
            Timestamp.from(wish.startsAt()), wish.partySize(), wish.occasion().name(), wish.message(),
            wish.contactPhone().value(), party.status().name(), Timestamp.from(party.closesAt()),
            Timestamp.from(party.createdAt()), Timestamp.from(party.updatedAt()));
        extras.replace(party.id(), place.businessId(), wish.extras());
    }

    @Override
    public Optional<PartyRequest> findById(UUID id) {
        return read("where id = ?", id).stream().findFirst();
    }

    @Override
    public Optional<PartyRequest> findForUpdate(UUID id) {
        return read("where id = ? for update", id).stream().findFirst();
    }

    @Override
    public void update(PartyRequest party) {
        var proposal = party.proposal();
        var price = proposal == null ? null : proposal.pricePerPerson();
        jdbc.update(
            """
            update booking.party_request
            set status = ?, reason = ?, closes_at = ?, proposal_id = ?, proposed_starts_at = ?, included = ?,
                price_per_person_minor_units = ?, currency = ?, whole_address = ?, booking_id = ?, updated_at = ?
            where id = ?
            """,
            party.status().name(), party.reason(), Timestamp.from(party.closesAt()),
            proposal == null ? null : proposal.id(), proposal == null ? null : Timestamp.from(proposal.startsAt()),
            proposal == null ? null : proposal.included(), price == null ? null : price.amountMinorUnits(),
            price == null ? null : price.currency().name(), proposal != null && proposal.wholeAddress(),
            party.bookingId(), Timestamp.from(party.updatedAt()), party.id());
        if (party.status() == PartyStatus.PROPOSED && proposal != null) {
            tables.replace(party.id(), party.place().businessId(), proposal.tables());
        }
    }

    @Override
    public Page<PartyRequest> list(PartyView view, PageRequest pageRequest) {
        var open = view == PartyView.OPEN;
        var where = open ? "where " + OPEN : "where not (" + OPEN + ")";
        var found = read(
            where + (open ? " order by starts_at, id" : " order by updated_at desc, id") + " limit ? offset ?",
            pageRequest.size(), pageRequest.offset());
        var total = jdbc.queryForObject("select count(*) from booking.party_request " + where, Long.class);
        return new Page<>(found, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    private List<PartyRequest> read(String filter, Object... arguments) {
        var rows = jdbc.query("select * from booking.party_request " + filter, PartyRow.MAPPER, arguments);
        var ids = rows.stream().map(PartyRow::id).toList();
        var extrasByParty = extras.of(ids);
        var tablesByParty = tables.of(ids);
        return rows.stream()
            .map(row -> row.toParty(
                extrasByParty.getOrDefault(row.id(), List.of()), tablesByParty.getOrDefault(row.id(), Set.of())))
            .toList();
    }
}
