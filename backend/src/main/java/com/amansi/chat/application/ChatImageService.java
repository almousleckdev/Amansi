package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatImage;
import com.amansi.chat.domain.ChatImageRepository;
import com.amansi.chat.domain.ImageSignature;
import com.amansi.platform.storage.DocumentStorageService;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.Clock;
import java.util.Set;
import java.util.UUID;

@Service
public class ChatImageService {

    static final long MAX_BYTES = 5L * 1024 * 1024;
    static final String DOCUMENT_TYPE = "chat_image";
    private static final Set<String> ACCEPTED_TYPES = Set.of("image/jpeg", "image/png", "image/webp");
    private static final int SIGNATURE_BYTES = 12;

    private final ChatUploadGate gate;
    private final ChatImageRepository images;
    private final DocumentStorageService storage;
    private final Clock clock;

    ChatImageService(ChatUploadGate gate, ChatImageRepository images, DocumentStorageService storage, Clock clock) {
        this.gate = gate;
        this.images = images;
        this.storage = storage;
        this.clock = clock;
    }

    public ChatImage upload(ChatActor actor, UUID conversationId, MultipartFile file) {
        gate.requireCanSend(actor, conversationId);
        requireValid(file);
        gate.requireNotTooFast(actor);
        var url = storage.upload(conversationId, DOCUMENT_TYPE, file);
        var image = new ChatImage(UUID.randomUUID(), conversationId, actor.party(), actor.accountId(), url, clock.instant());
        images.insert(image);
        return image;
    }

    private static void requireValid(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("the image is empty");
        }
        if (file.getSize() > MAX_BYTES) {
            throw new IllegalArgumentException("the image must be 5 MB or smaller");
        }
        var type = file.getContentType();
        if (type == null || !ACCEPTED_TYPES.contains(type.toLowerCase())) {
            throw new IllegalArgumentException("the image must be a JPEG, PNG or WebP image");
        }
        if (!ImageSignature.matches(type, headerOf(file))) {
            throw new IllegalArgumentException("the file is not a valid image");
        }
    }

    private static byte[] headerOf(MultipartFile file) {
        try (var stream = file.getInputStream()) {
            return stream.readNBytes(SIGNATURE_BYTES);
        } catch (IOException failure) {
            throw new IllegalArgumentException("the image could not be read");
        }
    }
}
