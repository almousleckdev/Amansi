package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingCustomerActivityReader;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcBookingCustomerActivityReader implements BookingCustomerActivityReader {

    private final JdbcTemplate jdbc;

    JdbcBookingCustomerActivityReader(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean hasOpenWork(UUID customerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from booking.booking where customer_id = ? and status in ('PENDING', 'ACCEPTED') and slot_start > now())",
            Boolean.class, customerId));
    }
}
