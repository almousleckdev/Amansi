package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record Notification(
    UUID id,
    UUID recipientId,
    NotificationType type,
    Map<String, String> params,
    Instant createdAt,
    @Nullable Instant readAt) {

    public Notification {
        params = Map.copyOf(params);
    }

    public static Notification create(UUID recipientId, NotificationType type, Map<String, String> params, Instant now) {
        return new Notification(UUID.randomUUID(), recipientId, type, params, now, null);
    }

    public boolean isRead() {
        return readAt != null;
    }
}
