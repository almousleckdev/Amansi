package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatImageRepository;
import com.amansi.chat.domain.ChatVoiceUploadRepository;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.VoiceNote;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.util.UUID;

@Component
class MessageAttachments {

    private final ChatImageRepository images;
    private final ChatVoiceUploadRepository voices;

    MessageAttachments(ChatImageRepository images, ChatVoiceUploadRepository voices) {
        this.images = images;
        this.voices = voices;
    }

    @Nullable String consumeImage(ChatActor actor, UUID conversationId, SendCommand command, Instant now) {
        if (command.kind() != MessageKind.IMAGE) {
            return null;
        }
        if (command.imageId() == null) {
            throw new IllegalArgumentException("an image message needs an uploaded image");
        }
        return images.consume(command.imageId(), conversationId, actor.party(), now)
            .orElseThrow(() -> new IllegalArgumentException("this image is unknown or was already sent"))
            .url();
    }

    @Nullable VoiceNote consumeVoice(ChatActor actor, UUID conversationId, SendCommand command, Instant now) {
        if (command.kind() != MessageKind.VOICE) {
            return null;
        }
        if (command.voiceId() == null) {
            throw new IllegalArgumentException("a voice message needs an uploaded recording");
        }
        return voices.consume(command.voiceId(), conversationId, actor.party(), now)
            .orElseThrow(() -> new IllegalArgumentException("this recording is unknown or was already sent"));
    }
}
