package com.amansi.chat.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record MessageResponse(
    UUID id,
    UUID conversationId,
    long sequence,
    String senderRole,
    boolean mine,
    String kind,
    @Nullable String body,
    @Nullable String imageUrl,
    @Nullable String voiceUrl,
    @Nullable Long voiceDurationMs,
    @Nullable String callOutcome,
    @Nullable Long callDurationMs,
    Instant createdAt,
    UUID clientMessageId,
    @Nullable String status,
    @Nullable String orderReference) {
}
