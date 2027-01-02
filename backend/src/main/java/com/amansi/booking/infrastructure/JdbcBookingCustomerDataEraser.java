package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.BookingCustomerDataEraser;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcBookingCustomerDataEraser implements BookingCustomerDataEraser {

    private final JdbcTemplate jdbc;

    JdbcBookingCustomerDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID customerId) {
        jdbc.update(
            "update booking.booking set contact_phone = ?, note = null where customer_id = ?",
            PhoneNumber.erasedFor(customerId).value(), customerId);
        jdbc.update(
            "update booking.party_request set contact_phone = ?, message = null where customer_id = ?",
            PhoneNumber.erasedFor(customerId).value(), customerId);
        jdbc.update("delete from booking.reminders_switched_off where customer_id = ?", customerId);
        jdbc.update("delete from booking.table_watch where customer_id = ?", customerId);
    }
}
