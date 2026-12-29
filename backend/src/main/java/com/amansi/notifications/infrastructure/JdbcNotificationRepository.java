package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

@Repository
class JdbcNotificationRepository implements NotificationRepository {

    private static final TypeReference<Map<String, String>> PARAMS = new TypeReference<>() {
    };

    private final JdbcTemplate jdbc;
    private final ObjectMapper mapper;

    JdbcNotificationRepository(JdbcTemplate jdbc, ObjectMapper mapper) {
        this.jdbc = jdbc;
        this.mapper = mapper;
    }

    @Override
    public void insert(Notification notification) {
        jdbc.update("""
            insert into notifications.notification (id, recipient_id, type, params, created_at)
            values (?, ?, ?, ?::jsonb, ?)
            """,
            notification.id(), notification.recipientId(), notification.type().name(),
            mapper.writeValueAsString(notification.params()), Timestamp.from(notification.createdAt()));
    }

    @Override
    public Page<Notification> pageOf(UUID recipientId, PageRequest pageRequest) {
        var total = jdbc.queryForObject(
            "select count(*) from notifications.notification where recipient_id = ? and cleared_at is null", Long.class, recipientId);
        var items = jdbc.query("""
            select id, recipient_id, type, params::text as params, created_at, read_at
            from notifications.notification where recipient_id = ? and cleared_at is null
            order by created_at desc, id limit ? offset ?
            """,
            (rs, rowNum) -> {
                var readAt = rs.getTimestamp("read_at");
                return new Notification(
                    rs.getObject("id", UUID.class), rs.getObject("recipient_id", UUID.class),
                    NotificationType.valueOf(rs.getString("type")),
                    mapper.readValue(rs.getString("params"), PARAMS), rs.getTimestamp("created_at").toInstant(),
                    readAt == null ? null : readAt.toInstant());
            },
            recipientId, pageRequest.size(), pageRequest.offset());
        return new Page<>(items, pageRequest.page(), pageRequest.size(), total == null ? 0 : total);
    }

    @Override
    public long unreadCountOf(UUID recipientId) {
        var count = jdbc.queryForObject(
            "select count(*) from notifications.notification where recipient_id = ? and read_at is null and cleared_at is null",
            Long.class, recipientId);
        return count == null ? 0 : count;
    }

    @Override
    public boolean markRead(UUID recipientId, UUID notificationId, Instant now) {
        return jdbc.update("""
            update notifications.notification set read_at = coalesce(read_at, ?)
            where id = ? and recipient_id = ?
            """, Timestamp.from(now), notificationId, recipientId) == 1;
    }

    @Override
    public int markAllRead(UUID recipientId, Instant now) {
        return jdbc.update("""
            update notifications.notification set read_at = ? where recipient_id = ? and read_at is null
            """, Timestamp.from(now), recipientId);
    }

    @Override
    public int clearAll(UUID recipientId, Instant now) {
        return jdbc.update("""
            update notifications.notification set cleared_at = ? where recipient_id = ? and cleared_at is null
            """, Timestamp.from(now), recipientId);
    }
}
