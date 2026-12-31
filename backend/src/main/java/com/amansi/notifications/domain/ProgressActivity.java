package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ProgressActivity(
    UUID subjectId, UUID accountId, @Nullable AppleActivityToken token, String sessionId, Instant updatedAt) {
}
