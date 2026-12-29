package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.NotificationAccountDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcNotificationAccountDataEraser implements NotificationAccountDataEraser {

    private final JdbcTemplate jdbc;

    JdbcNotificationAccountDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID accountId) {
        jdbc.update(
            "delete from notifications.notification where recipient_id = ?",
            accountId);
        jdbc.update(
            "delete from notifications.device_token where account_id = ?",
            accountId);
        jdbc.update(
            "delete from notifications.call_device where account_id = ?",
            accountId);
        jdbc.update(
            "delete from notifications.order_activity where account_id = ?",
            accountId);
        jdbc.update(
            "delete from notifications.activity_device where account_id = ?",
            accountId);
    }
}
