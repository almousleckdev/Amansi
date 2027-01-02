package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.TableWatch;
import com.amansi.booking.domain.TableWatchScanRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcTableWatchScanRepository implements TableWatchScanRepository {

    private static final int BATCH = 500;

    private final JdbcTemplate jdbc;

    JdbcTableWatchScanRepository(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void removeBefore(LocalDate today) {
        jdbc.update("delete from booking.table_watch where day < ?", today);
    }

    @Override
    public List<TableWatch> claimToCheck(Instant now) {
        return jdbc.query(
            """
            update booking.table_watch set checked_at = ?
            where id in (
                select id from booking.table_watch
                where alerts < ?
                order by checked_at nulls first
                limit ?
                for update skip locked)
            returning *
            """,
            TableWatchRow.MAPPER, Timestamp.from(now), TableWatch.MOST_ALERTS, BATCH);
    }

    @Override
    public boolean claimOpening(UUID watchId, Instant openingAt) {
        return jdbc.update(
            """
            update booking.table_watch set opening_at = ?, alerts = alerts + 1
            where id = ? and opening_at is null and alerts < ?
            """,
            Timestamp.from(openingAt), watchId, TableWatch.MOST_ALERTS) == 1;
    }

    @Override
    public void tableTaken(UUID watchId) {
        jdbc.update("update booking.table_watch set opening_at = null where id = ? and opening_at is not null", watchId);
    }
}
