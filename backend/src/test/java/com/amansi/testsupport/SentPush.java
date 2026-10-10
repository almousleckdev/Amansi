package com.amansi.testsupport;

import com.amansi.notifications.domain.PushMessage;
import com.amansi.notifications.domain.PushPlatform;

public record SentPush(String token, PushPlatform platform, PushMessage message) {
}
