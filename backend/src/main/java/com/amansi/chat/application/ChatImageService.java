package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatImage;
import com.amansi.chat.domain.ChatImageRepository;
import com.amansi.chat.domain.ImageSignature;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.UUID;

@Service
public class ChatImageService {

    static final long MAX_BYTES = 5L * 1024 * 1024;
    static final String DOCUMENT_TYPE = "chat_image";
    static final int UPLOADS_PER_MINUTE = 10;
    private static final Set<String> ACCEPTED_TYPES = Set.of("image/jpeg", "image/png", "image/webp");
    private static final int SIGNATURE_BYTES = 12;

    private final ConversationAccessPolicy policy;
    private final ConversationLifecycleService lifecycle;
    private final ChatImageRepository images;
    private final DocumentStorageService storage;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    ChatImageService(
            ConversationAccessPolicy policy, ConversationLifecycleService lifecycle, ChatImageRepository images,
            DocumentStorageService storage, RateLimiter rateLimiter, Clock clock) {
        this.policy = policy;
        this.lifecycle = lifecycle;
        this.images = images;
        this.storage = storage;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    public ChatImage upload(ChatActor actor, UUID conversationId, MultipartFile file) {
        var conversation = lifecycle.reconcile(policy.requireParticipant(conversationId, actor));
        var access = policy.accessOf(conversation, actor);
        if (!access.canSend()) {
            throw access.refusal();
        }
        requireValid(file);
        var key = "chat:upload:" + actor.party().role() + ":" + actor.party().id() + ":" + actor.accountId();
        if (!rateLimiter.allowRequest(key, UPLOADS_PER_MINUTE, Duration.ofMinutes(1))) {
            throw new RateLimitedException("you are sending images too fast, please wait a moment");
        }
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
