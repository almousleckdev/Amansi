package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.OnlineSessionRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcOnlineSessionRepository implements OnlineSessionRepository {

    private final JdbcTemplate jdbc;

    JdbcOnlineSessionRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void openIfNone(UUID driverId, Instant now) {
        jdbc.update("""
            insert into deliverydispatch.driver_online_session (id, driver_id, started_at)
            values (?, ?, ?)
            on conflict (driver_id) where ended_at is null do nothing
            """, UUID.randomUUID(), driverId, Timestamp.from(now));
    }

    @Override
    public boolean closeOpen(UUID driverId, Instant endedAt) {
        return jdbc.update("""
            update deliverydispatch.driver_online_session
            set ended_at = greatest(started_at, ?)
            where driver_id = ? and ended_at is null
            """, Timestamp.from(endedAt), driverId) > 0;
    }

    @Override
    public List<UUID> driversWithOpenSession() {
        return jdbc.queryForList(
            "select driver_id from deliverydispatch.driver_online_session where ended_at is null", UUID.class);
    }

    @Override
    public long onlineSecondsBetween(UUID driverId, Instant from, Instant to) {
        var seconds = jdbc.queryForObject("""
            select coalesce(sum(extract(epoch from
                least(coalesce(ended_at, ?), ?) - greatest(started_at, ?))), 0)
            from deliverydispatch.driver_online_session
            where driver_id = ? and started_at < ? and coalesce(ended_at, ?) > ?
            """, Double.class,
            Timestamp.from(to), Timestamp.from(to), Timestamp.from(from), driverId, Timestamp.from(to),
            Timestamp.from(to), Timestamp.from(from));
        return seconds == null ? 0 : Math.round(seconds);
    }
}
