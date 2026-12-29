package com.amansi.notifications.domain;

import java.time.Instant;
import java.util.UUID;

public record IphoneActivityDevice(UUID accountId, AppleActivityToken token, String sessionId, Instant updatedAt) {
}
