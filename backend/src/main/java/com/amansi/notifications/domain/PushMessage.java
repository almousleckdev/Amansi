package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.util.Map;

public record PushMessage(
    String title, String body, Map<String, String> data, int timeToLiveSeconds, PushAlertKind kind,
    @Nullable Integer unread) {

    public PushMessage {
        data = Map.copyOf(data);
    }

    public PushMessage(String title, String body, Map<String, String> data, int timeToLiveSeconds, PushAlertKind kind) {
        this(title, body, data, timeToLiveSeconds, kind, null);
    }

    public PushMessage withUnread(int count) {
        return new PushMessage(title, body, data, timeToLiveSeconds, kind, count);
    }
}
