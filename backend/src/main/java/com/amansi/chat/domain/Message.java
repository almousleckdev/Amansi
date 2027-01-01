package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record Message(
    UUID id,
    UUID conversationId,
    long sequence,
    Party sender,
    UUID senderAccountId,
    UUID clientMessageId,
    MessageKind kind,
    @Nullable String body,
    @Nullable String imageUrl,
    @Nullable VoiceNote voice,
    @Nullable CallNote call,
    Instant createdAt,
    @Nullable UUID orderId,
    @Nullable String orderReference) {

    public static final int MAX_BODY_LENGTH = 2000;

    public Message {
        if (kind == MessageKind.TEXT && (body == null || body.isBlank())) {
            throw new IllegalArgumentException("a text message needs a body");
        }
        if (kind == MessageKind.TABLE_CHANGED && (body == null || body.isBlank())) {
            throw new IllegalArgumentException("a table change names the new tables");
        }
        if (kind == MessageKind.IMAGE && imageUrl == null) {
            throw new IllegalArgumentException("an image message needs an image");
        }
        if ((kind == MessageKind.VOICE) != (voice != null)) {
            throw new IllegalArgumentException("a voice message, and only a voice message, needs a recording");
        }
        if ((kind == MessageKind.CALL) != (call != null)) {
            throw new IllegalArgumentException("a call entry, and only a call entry, describes a call");
        }
        if (body != null && body.length() > MAX_BODY_LENGTH) {
            throw new IllegalArgumentException("a message can be at most " + MAX_BODY_LENGTH + " characters");
        }
    }
}
