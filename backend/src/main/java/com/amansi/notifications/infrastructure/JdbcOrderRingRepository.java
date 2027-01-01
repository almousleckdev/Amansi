package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.OrderRing;
import com.amansi.notifications.domain.OrderRingRepository;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Repository
class JdbcOrderRingRepository implements OrderRingRepository {

    private final JdbcTemplate jdbc;

    JdbcOrderRingRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void start(OrderRing ring, Instant nextRingAt) {
        jdbc.update("""
            insert into notifications.order_ring (order_id, business_id, notification_id, type, next_ring_at)
            values (?, ?, ?, ?, ?)
            on conflict (order_id) do nothing
            """, ring.orderId(), ring.businessId(), ring.notificationId(), ring.type().name(), Timestamp.from(nextRingAt));
    }

    @Override
    public List<OrderRing> claimDue(Instant now, Instant nextRingAt, int limit) {
        return jdbc.query("""
            with due as (
                select order_id from notifications.order_ring
                where next_ring_at <= ?
                order by next_ring_at
                limit ?
                for update skip locked
            )
            update notifications.order_ring ring set next_ring_at = ?
            from due where ring.order_id = due.order_id
            returning ring.order_id, ring.business_id, ring.notification_id, ring.type
            """,
            (rs, rowNum) -> new OrderRing(
                rs.getObject("order_id", UUID.class), rs.getObject("business_id", UUID.class),
                rs.getObject("notification_id", UUID.class), NotificationType.valueOf(rs.getString("type"))),
            Timestamp.from(now), limit, Timestamp.from(nextRingAt));
    }

    @Override
    public void stop(UUID orderId) {
        jdbc.update("delete from notifications.order_ring where order_id = ?", orderId);
    }
}
