package com.amansi.chat.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface ChatImageRepository {

    void insert(ChatImage image);

    Optional<ChatImage> consume(UUID imageId, UUID conversationId, Party uploader, Instant now);
}
