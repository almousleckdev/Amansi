package com.amansi.calls.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CallResponse(
    UUID id,
    UUID conversationId,
    String direction,
    String status,
    @Nullable String endReason,
    String counterpartName,
    @Nullable String counterpartAvatarUrl,
    @Nullable String counterpartPhone,
    Instant createdAt,
    @Nullable Instant connectedAt,
    @Nullable Instant endedAt,
    @Nullable Instant deadlineAt,
    Instant serverTime,
    @Nullable Long durationMs,
    boolean reconnecting,
    @Nullable JoinKeyResponse joinKey) {
}
