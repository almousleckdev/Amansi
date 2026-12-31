package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.ReminderPreferenceRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

@Repository
class JdbcReminderPreferenceRepository implements ReminderPreferenceRepository {

    private final JdbcTemplate jdbc;

    JdbcReminderPreferenceRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean areSwitchedOff(UUID customerId) {
        return Boolean.TRUE.equals(jdbc.queryForObject(
            "select exists (select 1 from booking.reminders_switched_off where customer_id = ?)", Boolean.class, customerId));
    }

    @Override
    public void switchOff(UUID customerId, Instant now) {
        jdbc.update(
            "insert into booking.reminders_switched_off (customer_id, switched_off_at) values (?, ?) on conflict do nothing",
            customerId, Timestamp.from(now));
    }

    @Override
    public void switchOn(UUID customerId) {
        jdbc.update("delete from booking.reminders_switched_off where customer_id = ?", customerId);
    }
}
