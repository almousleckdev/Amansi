package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingAgendaReader;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcBookingAgendaReader implements BookingAgendaReader {

    private final JdbcTemplate jdbc;

    JdbcBookingAgendaReader(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<UUID> acceptedStartingBetween(UUID locationId, Instant from, Instant to) {
        return jdbc.queryForList(
            """
            select id from booking.booking
            where location_id = ? and status = 'ACCEPTED' and starts_at >= ? and starts_at < ?
            order by starts_at, id
            """,
            UUID.class, locationId, Timestamp.from(from), Timestamp.from(to));
    }

    @Override
    public List<LocalDate> bookedDaysFrom(UUID locationId, Instant from, ZoneId zone) {
        return jdbc.queryForList(
            """
            select distinct (starts_at at time zone ?)::date as day from booking.booking
            where location_id = ? and status = 'ACCEPTED' and starts_at >= ?
            order by day
            """,
            LocalDate.class, zone.getId(), locationId, Timestamp.from(from));
    }
}
