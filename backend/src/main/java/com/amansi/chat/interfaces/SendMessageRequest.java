package com.amansi.chat.interfaces;

import com.amansi.chat.application.SendCommand;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record SendMessageRequest(
    @NotNull UUID clientMessageId,
    @NotNull MessageKind kind,
    @Size(max = Message.MAX_BODY_LENGTH) @Nullable String body,
    @Nullable UUID imageId,
    @Nullable UUID voiceId) {

    SendCommand toCommand() {
        return new SendCommand(clientMessageId, kind, body, imageId, voiceId);
    }
}
