package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingCapacityReader;
import com.amansi.booking.domain.BookingSlot;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Repository
class BookingCapacityReaderImpl implements BookingCapacityReader {

    private final JdbcTemplate adminJdbcTemplate;

    BookingCapacityReaderImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public Map<Instant, Integer> acceptedGuestsBySlot(
            UUID locationId, Instant from, Instant until, @Nullable UUID excludingBookingId) {
        var guests = new HashMap<Instant, Integer>();
        adminJdbcTemplate.query(
            """
            select slot_start, sum(party_size) as guests
            from booking.booking
            where location_id = ? and status = 'ACCEPTED' and slot_start >= ? and slot_start < ?
              and id is distinct from ?
            group by slot_start
            """,
            rs -> {
                guests.put(rs.getTimestamp("slot_start").toInstant(), rs.getInt("guests"));
            },
            locationId, Timestamp.from(from), Timestamp.from(until), excludingBookingId);
        return guests;
    }

    @Override
    public int acceptedGuests(UUID locationId, BookingSlot slot, @Nullable UUID excludingBookingId) {
        return acceptedGuestsBySlot(locationId, slot.start(), slot.end(), excludingBookingId)
            .getOrDefault(slot.start(), 0);
    }
}
