package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.NotificationBusinessDataEraser;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
class JdbcNotificationBusinessDataEraser implements NotificationBusinessDataEraser {

    private final JdbcTemplate jdbc;

    JdbcNotificationBusinessDataEraser(@Qualifier("adminJdbcTemplate") JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void eraseFor(UUID businessId) {
        jdbc.update(
            "delete from notifications.notification where recipient_id = ?",
            businessId);
        jdbc.update(
            "delete from notifications.device_token where business_id = ?",
            businessId);
        jdbc.update(
            "delete from notifications.order_ring where business_id = ?",
            businessId);
    }
}
