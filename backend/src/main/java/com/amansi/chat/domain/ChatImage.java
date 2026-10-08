package com.amansi.chat.domain;

import java.time.Instant;
import java.util.UUID;

public record ChatImage(
    UUID id, UUID conversationId, Party uploader, UUID uploaderAccountId, String url, Instant createdAt) {
}
