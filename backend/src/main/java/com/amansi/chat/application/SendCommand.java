package com.amansi.chat.application;

import com.amansi.chat.domain.MessageKind;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record SendCommand(
    UUID clientMessageId, MessageKind kind, @Nullable String body, @Nullable UUID imageId, @Nullable UUID voiceId) {
}
