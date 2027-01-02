package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.AcceptedVisit;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.SeatOccupancy;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;

@Repository
class BookingCapacityReaderImpl implements BookingCapacityReader {

    private final JdbcTemplate adminJdbcTemplate;

    BookingCapacityReaderImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public SeatOccupancy occupancyBetween(
            UUID locationId, Instant from, Instant until, @Nullable UUID excludingBookingId) {
        var visits = adminJdbcTemplate.query(
            """
            select starts_at, duration_minutes, party_size,
                   array(select t.table_id from booking.booking_table t where t.booking_id = booking.id and t.held) as tables,
                   exists (select 1 from booking.party_request p where p.booking_id = booking.id and p.whole_address) as whole_address
            from booking.booking
            where location_id = ? and status = 'ACCEPTED' and left_at is null
              and attendance is distinct from 'NO_SHOW' and starts_at > ? and starts_at < ?
              and starts_at + make_interval(mins => duration_minutes) > ?
              and id is distinct from ?
            """,
            (rs, row) -> {
                var startsAt = rs.getTimestamp("starts_at").toInstant();
                return new AcceptedVisit(
                    startsAt, startsAt.plus(Duration.ofMinutes(rs.getInt("duration_minutes"))), rs.getInt("party_size"),
                    Set.of((UUID[]) rs.getArray("tables").getArray()), rs.getBoolean("whole_address"));
            },
            locationId, Timestamp.from(from.minus(Booking.LONGEST_VISIT)), Timestamp.from(until), Timestamp.from(from),
            excludingBookingId);
        return new SeatOccupancy(visits);
    }
}
