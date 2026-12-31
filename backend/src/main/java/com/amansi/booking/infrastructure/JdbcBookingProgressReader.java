package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingProgressFacts;
import com.amansi.booking.domain.BookingProgressReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcBookingProgressReader implements BookingProgressReader {

    private final JdbcTemplate jdbc;

    JdbcBookingProgressReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<BookingProgressFacts> find(UUID bookingId) {
        return jdbc.query(
            """
            select customer_id, business_display_name, starts_at, party_size,
                   status = 'ACCEPTED' and attendance is null and not exists (
                       select 1 from booking.reminders_switched_off off where off.customer_id = b.customer_id) as expected
            from booking.booking b
            where id = ? and customer_id is not null
            """,
            (rs, row) -> new BookingProgressFacts(
                rs.getObject("customer_id", UUID.class), rs.getString("business_display_name"),
                rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size"), rs.getBoolean("expected")),
            bookingId).stream().findFirst();
    }

    @Override
    public List<UUID> acceptedOf(UUID customerId, Instant startsAfter, Instant startsUpTo) {
        return jdbc.queryForList(
            """
            select id from booking.booking
            where customer_id = ? and status = 'ACCEPTED' and starts_at > ? and starts_at <= ?
            order by starts_at
            """,
            UUID.class, customerId, Timestamp.from(startsAfter), Timestamp.from(startsUpTo));
    }
}
