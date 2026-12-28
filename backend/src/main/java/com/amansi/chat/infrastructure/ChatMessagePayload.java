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
    @Nullable String voiceUrl,
    @Nullable Long voiceDurationMs,
    @Nullable String callOutcome,
    @Nullable Long callDurationMs,
    Instant createdAt) {

    static ChatMessagePayload of(Message message) {
        var voice = message.voice();
        var call = message.call();
        return new ChatMessagePayload(
            message.id(), message.conversationId(), message.sequence(), message.sender().role().name(),
            message.clientMessageId(), message.kind().name(), message.body(), message.imageUrl(),
            voice == null ? null : voice.url(), voice == null ? null : voice.duration().toMillis(),
            call == null ? null : call.outcome().name(),
            call == null || call.duration() == null ? null : call.duration().toMillis(),
            message.createdAt());
    }
}
