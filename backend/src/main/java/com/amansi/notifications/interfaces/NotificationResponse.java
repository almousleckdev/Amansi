package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.Notification;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record NotificationResponse(UUID id, String type, Map<String, String> params, Instant createdAt, boolean read) {

    static NotificationResponse from(Notification notification) {
        return new NotificationResponse(
            notification.id(), notification.type().name(), notification.params(), notification.createdAt(),
            notification.isRead());
    }
}
