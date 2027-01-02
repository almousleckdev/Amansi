package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.LapsedParty;
import com.amansi.booking.domain.PartyFollowUpRepository;
import com.amansi.booking.domain.PartyPlace;
import com.amansi.booking.domain.PartyRule;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcPartyFollowUpRepository implements PartyFollowUpRepository {

    private static final int BATCH = 200;

    private static final RowMapper<LapsedParty> PARTY = (rs, row) -> new LapsedParty(
        rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class),
        new PartyPlace(
            rs.getObject("business_id", UUID.class), rs.getObject("location_id", UUID.class),
            rs.getString("business_display_name"), rs.getString("location_name")),
        rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size"), rs.getObject("proposal_id") != null);

    private final JdbcTemplate jdbc;

    JdbcPartyFollowUpRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<LapsedParty> closeDue(Instant now) {
        return jdbc.query(
            """
            update booking.party_request
            set status = 'EXPIRED', updated_at = ?
            where id in (
                select id from booking.party_request
                where status in ('WAITING', 'PROPOSED') and closes_at <= ?
                order by closes_at
                limit ?
                for update skip locked)
            returning *
            """,
            PARTY, Timestamp.from(now), Timestamp.from(now), BATCH);
    }

    @Override
    public List<LapsedParty> claimReminders(Instant now) {
        return jdbc.query(
            """
            update booking.party_request
            set restaurant_reminded_at = ?
            where id in (
                select id from booking.party_request
                where status = 'WAITING' and restaurant_reminded_at is null and created_at <= ?
                order by created_at
                limit ?
                for update skip locked)
            returning *
            """,
            PARTY, Timestamp.from(now), Timestamp.from(now.minus(PartyRule.REMINDED_AFTER)), BATCH);
    }
}
