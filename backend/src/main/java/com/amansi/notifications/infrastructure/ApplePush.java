package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.ApplePushEnvironment;

import java.time.Instant;
import java.util.Map;

record ApplePush(
    String subject, String token, ApplePushEnvironment environment, String type, String topic, Instant expiresAt,
    Map<String, Object> body) {
}
