package com.amansi.chat.application;

import com.amansi.chat.domain.CallOutcome;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Duration;
import java.util.UUID;

@NamedInterface
public record CallLogEntry(
    UUID conversationId, ConversationSide callerSide, UUID callerId, CallOutcome outcome,
    @Nullable Duration duration) {
}
