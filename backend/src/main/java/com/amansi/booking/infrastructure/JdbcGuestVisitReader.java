package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.GuestVisitReader;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

@Repository
class JdbcGuestVisitReader implements GuestVisitReader {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcGuestVisitReader(JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Map<UUID, Integer> visitsBefore(Collection<UUID> bookingIds) {
        return counted(
            """
            select b.id, count(*) as visits
            from booking.booking b
            join booking.booking earlier
                on earlier.customer_id = b.customer_id and earlier.business_id = b.business_id
                and earlier.attendance = 'ARRIVED' and earlier.starts_at < b.starts_at
            where b.id in (:ids)
            group by b.id
            """,
            bookingIds);
    }

    @Override
    public Map<UUID, Integer> visitsOf(Collection<UUID> customerIds) {
        return counted(
            """
            select customer_id as id, count(*) as visits
            from booking.booking
            where customer_id in (:ids) and attendance = 'ARRIVED'
            group by customer_id
            """,
            customerIds);
    }

    @Override
    public int missedBy(UUID customerId, Instant start) {
        return Objects.requireNonNull(jdbc.queryForObject(
            """
            select count(*) from booking.booking
            where customer_id = :customer and attendance = 'NO_SHOW' and starts_at >= :start
            """,
            Map.of("customer", customerId, "start", Timestamp.from(start)), Integer.class));
    }

    private Map<UUID, Integer> counted(String sql, Collection<UUID> ids) {
        var visits = new HashMap<UUID, Integer>();
        if (!ids.isEmpty()) {
            jdbc.query(
                sql,
                Map.of("ids", ids),
                rs -> {
                    visits.put(rs.getObject("id", UUID.class), rs.getInt("visits"));
                });
        }
        return visits;
    }
}
