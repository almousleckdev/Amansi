package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.UnansweredRequest;
import com.amansi.booking.domain.UnansweredRequestRepository;
import com.amansi.booking.domain.UnansweredRequestRule;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcUnansweredRequestRepository implements UnansweredRequestRepository {

    private static final int BATCH = 200;

    private static final RowMapper<UnansweredRequest> REQUEST = (rs, row) -> new UnansweredRequest(
        rs.getObject("customer_id", UUID.class), rs.getObject("business_id", UUID.class),
        rs.getString("business_display_name"), rs.getString("location_name"), rs.getTimestamp("starts_at").toInstant(),
        rs.getInt("party_size"));

    private final JdbcTemplate jdbc;

    JdbcUnansweredRequestRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<UnansweredRequest> closeDue(Instant now) {
        return jdbc.query(
            """
            update booking.booking
            set status = 'DECLINED', unanswered = true, responded_at = ?, updated_at = ?
            where id in (
                select id from booking.booking
                where status = 'PENDING' and (requested_at <= ? or starts_at <= ?)
                order by requested_at
                limit ?
                for update skip locked)
            returning customer_id, business_id, business_display_name, location_name, starts_at, party_size
            """,
            REQUEST, Timestamp.from(now), Timestamp.from(now),
            Timestamp.from(now.minus(UnansweredRequestRule.STAYS_OPEN)),
            Timestamp.from(now.plus(UnansweredRequestRule.CLOSES_BEFORE_START)), BATCH);
    }

    @Override
    public List<UnansweredRequest> claimReminders(Instant now) {
        return jdbc.query(
            """
            update booking.booking
            set restaurant_reminded_at = ?
            where id in (
                select id from booking.booking
                where status = 'PENDING' and restaurant_reminded_at is null and requested_at <= ?
                order by requested_at
                limit ?
                for update skip locked)
            returning customer_id, business_id, business_display_name, location_name, starts_at, party_size
            """,
            REQUEST, Timestamp.from(now), Timestamp.from(now.minus(UnansweredRequestRule.REMINDED_AFTER)), BATCH);
    }
}
