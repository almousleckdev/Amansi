package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.AddedGuestEraser;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcAddedGuestEraser implements AddedGuestEraser {

    private static final String ERASED_PHONE = PhoneNumber.erasedFor(new UUID(0, 0)).value();

    private final JdbcTemplate jdbc;

    JdbcAddedGuestEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public int eraseBookedUntil(Instant moment) {
        return jdbc.update(
            "update booking.booking set guest_name = null, contact_phone = ? where guest_name is not null and starts_at <= ?",
            ERASED_PHONE, Timestamp.from(moment));
    }
}
