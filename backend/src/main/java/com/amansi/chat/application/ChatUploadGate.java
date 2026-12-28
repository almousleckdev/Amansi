package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.UUID;

@Component
class ChatUploadGate {

    static final int UPLOADS_PER_MINUTE = 10;

    private final ConversationAccessPolicy policy;
    private final ConversationLifecycleService lifecycle;
    private final RateLimiter rateLimiter;

    ChatUploadGate(ConversationAccessPolicy policy, ConversationLifecycleService lifecycle, RateLimiter rateLimiter) {
        this.policy = policy;
        this.lifecycle = lifecycle;
        this.rateLimiter = rateLimiter;
    }

    void requireCanSend(ChatActor actor, UUID conversationId) {
        var conversation = lifecycle.reconcile(policy.requireParticipant(conversationId, actor));
        var access = policy.accessOf(conversation, actor);
        if (!access.canSend()) {
            throw access.refusal();
        }
    }

    void requireNotTooFast(ChatActor actor) {
        var key = "chat:upload:" + actor.party().role() + ":" + actor.party().id() + ":" + actor.accountId();
        if (!rateLimiter.allowRequest(key, UPLOADS_PER_MINUTE, Duration.ofMinutes(1))) {
            throw new RateLimitedException("you are sending files too fast, please wait a moment");
        }
    }
}
