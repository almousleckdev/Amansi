package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.Message;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

record ChatMessagePayload(
    UUID id,
    UUID conversationId,
    long sequence,
    String senderRole,
    UUID clientMessageId,
    String kind,
    @Nullable String body,
    @Nullable String imageUrl,
    Instant createdAt) {

    static ChatMessagePayload of(Message message) {
        return new ChatMessagePayload(
            message.id(), message.conversationId(), message.sequence(), message.sender().role().name(),
            message.clientMessageId(), message.kind().name(), message.body(), message.imageUrl(), message.createdAt());
    }
}
