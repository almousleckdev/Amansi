package com.amansi.booking.infrastructure;

import com.amansi.booking.domain.GuestVisitReader;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@Repository
class JdbcGuestVisitReader implements GuestVisitReader {

    private final NamedParameterJdbcTemplate jdbc;

    JdbcGuestVisitReader(JdbcTemplate jdbc) {
        this.jdbc = new NamedParameterJdbcTemplate(jdbc);
    }

    @Override
    public Map<UUID, Integer> visitsBefore(Collection<UUID> bookingIds) {
        var visits = new HashMap<UUID, Integer>();
        if (!bookingIds.isEmpty()) {
            jdbc.query(
                """
                select b.id, count(*) as visits
                from booking.booking b
                join booking.booking earlier
                    on earlier.customer_id = b.customer_id and earlier.business_id = b.business_id
                    and earlier.attendance = 'ARRIVED' and earlier.starts_at < b.starts_at
                where b.id in (:ids)
                group by b.id
                """,
                Map.of("ids", bookingIds),
                rs -> {
                    visits.put(rs.getObject("id", UUID.class), rs.getInt("visits"));
                });
        }
        return visits;
    }
}
