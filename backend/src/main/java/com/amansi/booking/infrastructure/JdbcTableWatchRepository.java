package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.TableWatch;
import com.amansi.booking.domain.TableWatchRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcTableWatchRepository implements TableWatchRepository {

    private final JdbcTemplate jdbc;

    JdbcTableWatchRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void lockCustomer(UUID customerId) {
        jdbc.queryForObject(
            "select pg_advisory_xact_lock(hashtextextended(?, 0))::text", String.class, "table-watch:" + customerId);
    }

    @Override
    public int countBesides(UUID locationId, LocalDate day, LocalDate today) {
        return Objects.requireNonNull(jdbc.queryForObject(
            "select count(*) from booking.table_watch where day >= ? and not (location_id = ? and day = ?)",
            Integer.class, today, locationId, day));
    }

    @Override
    public TableWatch save(TableWatch watch) {
        return Objects.requireNonNull(jdbc.queryForObject(
            """
            insert into booking.table_watch
                (id, customer_id, business_id, location_id, business_name, location_name, day, party_size, from_time,
                 until_time, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (customer_id, location_id, day) do update
            set party_size = excluded.party_size, from_time = excluded.from_time, until_time = excluded.until_time,
                opening_at = null, alerts = 0, checked_at = null
            returning *
            """,
            TableWatchRow.MAPPER, watch.id(), watch.customerId(), watch.businessId(), watch.locationId(), watch.businessName(),
            watch.locationName(), watch.day(), watch.partySize(), watch.from(), watch.until(), Timestamp.from(watch.createdAt())));
    }

    @Override
    public List<TableWatch> comingFrom(LocalDate today) {
        return jdbc.query(
            "select * from booking.table_watch where day >= ? order by day, from_time, id", TableWatchRow.MAPPER, today);
    }

    @Override
    public boolean remove(UUID id) {
        return jdbc.update("delete from booking.table_watch where id = ?", id) == 1;
    }

    @Override
    public void removeFor(UUID locationId, LocalDate day) {
        jdbc.update("delete from booking.table_watch where location_id = ? and day = ?", locationId, day);
    }
}
