package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingContact;
import com.amansi.booking.domain.BookingContactReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class JdbcBookingContactReader implements BookingContactReader {

    private static final String SELECT = """
        select * from (
            select id, customer_id, business_id, starts_at, party_size, status = 'ACCEPTED' as accepted,
                   case status
                       when 'PENDING' then starts_at > ?
                       when 'ACCEPTED' then starts_at + duration_minutes * interval '1 minute' > ?
                           and attendance is distinct from 'NO_SHOW' and left_at is null
                       else false
                   end as open,
                   array(
                       select given.table_id from booking.booking_table given
                       where given.booking_id = asked.id and asked.status = 'ACCEPTED') as table_ids
            from booking.booking asked
            where customer_id is not null
        ) contact
        """;

    private static final RowMapper<BookingContact> CONTACT = (rs, row) -> new BookingContact(
        rs.getObject("id", UUID.class), rs.getObject("customer_id", UUID.class), rs.getObject("business_id", UUID.class),
        rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size"), rs.getBoolean("accepted"),
        List.of((UUID[]) rs.getArray("table_ids").getArray()), rs.getBoolean("open"));

    private final JdbcTemplate jdbc;

    JdbcBookingContactReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public Optional<BookingContact> find(UUID bookingId, Instant now) {
        return jdbc.query(SELECT + "where id = ?", CONTACT, Timestamp.from(now), Timestamp.from(now), bookingId)
            .stream().findFirst();
    }

    @Override
    public Optional<BookingContact> nextOpenBetween(UUID customerId, UUID businessId, Instant now) {
        return jdbc.query(
            SELECT + "where customer_id = ? and business_id = ? and open order by starts_at limit 1", CONTACT,
            Timestamp.from(now), Timestamp.from(now), customerId, businessId).stream().findFirst();
    }
}
