package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.ReminderPreferenceSystemRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.Set;
import java.util.UUID;

@Repository
class JdbcReminderPreferenceSystemRepository implements ReminderPreferenceSystemRepository {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcReminderPreferenceSystemRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Set<UUID> switchedOffAmong(Collection<UUID> customerIds) {
        if (customerIds.isEmpty()) {
            return Set.of();
        }
        return Set.copyOf(jdbc.queryForList(
            "select customer_id from booking.reminders_switched_off where customer_id in (:ids)",
            new MapSqlParameterSource("ids", customerIds), UUID.class));
    }
}
