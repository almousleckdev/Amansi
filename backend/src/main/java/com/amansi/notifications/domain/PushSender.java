package com.amansi.notifications.domain;

public interface PushSender {

    PushOutcome send(String token, PushPlatform platform, PushMessage message);
}
