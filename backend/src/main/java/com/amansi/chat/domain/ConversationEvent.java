package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ConversationEvent(
    UUID id, UUID conversationId, ConversationEventType type, @Nullable String reason, Instant createdAt) {

    public static ConversationEvent of(UUID conversationId, ConversationEventType type, @Nullable String reason, Instant now) {
        return new ConversationEvent(UUID.randomUUID(), conversationId, type, reason, now);
    }
}
