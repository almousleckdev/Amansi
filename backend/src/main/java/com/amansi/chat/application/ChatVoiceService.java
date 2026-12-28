package com.amansi.chat.application;

import com.amansi.chat.domain.AudioSignature;
import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatVoiceUpload;
import com.amansi.chat.domain.ChatVoiceUploadRepository;
import com.amansi.chat.domain.VoiceNote;
import com.amansi.platform.storage.AudioStorageService;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.Clock;
import java.time.Duration;
import java.util.Locale;
import java.util.UUID;

@Service
public class ChatVoiceService {

    static final long MAX_BYTES = 5L * 1024 * 1024;
    static final String DOCUMENT_TYPE = "chat_voice";

    private final ChatUploadGate gate;
    private final ChatVoiceUploadRepository uploads;
    private final AudioStorageService storage;
    private final Clock clock;

    ChatVoiceService(
            ChatUploadGate gate, ChatVoiceUploadRepository uploads, AudioStorageService storage, Clock clock) {
        this.gate = gate;
        this.uploads = uploads;
        this.storage = storage;
        this.clock = clock;
    }

    public ChatVoiceUpload upload(ChatActor actor, UUID conversationId, MultipartFile file, Duration duration) {
        gate.requireCanSend(actor, conversationId);
        requireValid(file);
        VoiceNote.requireAllowed(duration);
        gate.requireNotTooFast(actor);
        var voice = new VoiceNote(storage.uploadAudio(conversationId, DOCUMENT_TYPE, file), duration);
        var upload = new ChatVoiceUpload(
            UUID.randomUUID(), conversationId, actor.party(), actor.accountId(), voice, clock.instant());
        uploads.insert(upload);
        return upload;
    }

    private static void requireValid(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("the voice message is empty");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new IllegalArgumentException("the voice message must be 5 MB or smaller");
        }
        if (!AudioSignature.matches(typeOf(file), headerOf(file))) {
            throw new IllegalArgumentException("the voice message must be an MP4, WebM or Ogg recording");
        }
    }

    private static String typeOf(MultipartFile file) {
        var declared = file.getContentType();
        return declared == null ? "" : declared.split(";", 2)[0].strip().toLowerCase(Locale.ROOT);
    }

    private static byte[] headerOf(MultipartFile file) {
        try (var stream = file.getInputStream()) {
            return stream.readNBytes(AudioSignature.BYTES);
        } catch (IOException failure) {
            throw new IllegalArgumentException("the voice message could not be read");
        }
    }
}
