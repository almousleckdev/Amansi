package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record DeviceToken(
    UUID accountId, @Nullable UUID businessId, String token, PushPlatform platform, String locale, Instant updatedAt) {
}
