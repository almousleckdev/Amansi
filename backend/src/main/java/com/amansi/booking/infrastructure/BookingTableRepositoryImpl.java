package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingTableRepository;
import com.amansi.booking.domain.TableBooking;
import org.jspecify.annotations.Nullable;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

@Repository
class BookingTableRepositoryImpl implements BookingTableRepository {

    private final JdbcTemplate jdbc;
    private final NamedParameterJdbcTemplate named;

    BookingTableRepositoryImpl(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
        this.named = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public void hold(Booking booking, Set<UUID> tableIds) {
        replace(booking, tableIds, null);
    }

    @Override
    public void move(Booking booking, Set<UUID> tableIds, Instant movedAt) {
        replace(booking, tableIds, Timestamp.from(movedAt));
    }

    private void replace(Booking booking, Set<UUID> tableIds, @Nullable Timestamp movedAt) {
        forget(booking.id());
        jdbc.batchUpdate(
            """
            insert into booking.booking_table (booking_id, table_id, business_id, starts_at, ends_at, moved_at)
            values (?, ?, ?, ?, ?, ?)
            """,
            tableIds.stream().map(tableId -> new Object[] {
                booking.id(), tableId, booking.businessId(), Timestamp.from(booking.startsAt()),
                Timestamp.from(booking.endsAt()), movedAt}).toList());
    }

    @Override
    public void free(UUID bookingId) {
        jdbc.update("update booking.booking_table set held = false where booking_id = ? and held", bookingId);
    }

    @Override
    public void forget(UUID bookingId) {
        jdbc.update("delete from booking.booking_table where booking_id = ?", bookingId);
    }

    @Override
    public Map<UUID, List<UUID>> tablesOf(Collection<UUID> bookingIds) {
        var tables = new HashMap<UUID, List<UUID>>();
        if (!bookingIds.isEmpty()) {
            named.query(
                "select booking_id, table_id from booking.booking_table where booking_id in (:ids)",
                Map.of("ids", bookingIds),
                rs -> {
                    tables.computeIfAbsent(rs.getObject("booking_id", UUID.class), id -> new ArrayList<>())
                        .add(rs.getObject("table_id", UUID.class));
                });
        }
        return tables;
    }

    @Override
    public Map<UUID, Instant> movesOf(Collection<UUID> bookingIds) {
        var moves = new HashMap<UUID, Instant>();
        if (!bookingIds.isEmpty()) {
            named.query(
                "select distinct booking_id, moved_at from booking.booking_table where booking_id in (:ids) and moved_at is not null",
                Map.of("ids", bookingIds),
                rs -> {
                    moves.put(rs.getObject("booking_id", UUID.class), rs.getTimestamp("moved_at").toInstant());
                });
        }
        return moves;
    }

    @Override
    public List<TableBooking> comingAt(UUID tableId, Instant now) {
        return jdbc.query(
            """
            select b.id, b.starts_at, b.party_size
            from booking.booking_table t
            join booking.booking b on b.id = t.booking_id
            where t.table_id = ? and t.held and t.ends_at > ?
            order by b.starts_at
            """,
            (rs, row) -> new TableBooking(
                rs.getObject("id", UUID.class), rs.getTimestamp("starts_at").toInstant(), rs.getInt("party_size")),
            tableId, Timestamp.from(now));
    }
}
