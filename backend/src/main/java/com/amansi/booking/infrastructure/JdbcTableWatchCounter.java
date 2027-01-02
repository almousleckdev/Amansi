package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.TableWatchCounter;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcTableWatchCounter implements TableWatchCounter {

    private final JdbcTemplate jdbc;

    JdbcTableWatchCounter(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public int waitingFor(UUID locationId, LocalDate day) {
        return Objects.requireNonNull(jdbc.queryForObject(
            "select count(*) from booking.table_watch where location_id = ? and day = ?", Integer.class, locationId, day));
    }
}
