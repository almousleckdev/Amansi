package com.amansi.chat.domain;

import java.time.Instant;
import java.util.UUID;

public record ChatVoiceUpload(
    UUID id, UUID conversationId, Party uploader, UUID uploaderAccountId, VoiceNote voice, Instant createdAt) {
}
