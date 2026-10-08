package com.amansi.chat.infrastructure;

import com.amansi.chat.domain.ChatEvent;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

record ChatEventPayload(
    String type,
    @Nullable UUID conversationId,
    @Nullable ChatMessagePayload message,
    @Nullable String role,
    @Nullable Long sequence,
    @Nullable Boolean online) {

    static ChatEventPayload of(ChatEvent event) {
        return new ChatEventPayload(
            event.type().name(), event.conversationId(),
            event.message() == null ? null : ChatMessagePayload.of(event.message()),
            event.subject() == null ? null : event.subject().role().name(), event.sequence(), event.online());
    }
}
