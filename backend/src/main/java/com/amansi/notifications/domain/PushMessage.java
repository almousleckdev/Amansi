package com.amansi.notifications.domain;

import java.util.Map;

public record PushMessage(String title, String body, Map<String, String> data, int timeToLiveSeconds, PushAlertKind kind) {

    public PushMessage {
        data = Map.copyOf(data);
    }
}
