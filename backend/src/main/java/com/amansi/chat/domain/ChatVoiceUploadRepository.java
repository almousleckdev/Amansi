package com.amansi.chat.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface ChatVoiceUploadRepository {

    void insert(ChatVoiceUpload upload);

    Optional<VoiceNote> consume(UUID voiceId, UUID conversationId, Party uploader, Instant now);
}
