package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.sharedkernel.RateLimiter;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.UUID;

@Service
public class TypingService {

    private static final Duration WINDOW = Duration.ofSeconds(2);

    private final ConversationRepository conversations;
    private final ConversationAccessPolicy policy;
    private final ChatEventPublisher events;
    private final RateLimiter rateLimiter;

    TypingService(
            ConversationRepository conversations, ConversationAccessPolicy policy, ChatEventPublisher events,
            RateLimiter rateLimiter) {
        this.conversations = conversations;
        this.policy = policy;
        this.events = events;
        this.rateLimiter = rateLimiter;
    }

    public void typing(ChatActor actor, UUID conversationId) {
        var key = "chat:typing:" + conversationId + ":" + actor.party().role() + ":" + actor.party().id();
        if (!rateLimiter.allowRequest(key, 1, WINDOW)) {
            return;
        }
        conversations.findById(conversationId)
            .filter(conversation -> conversation.involves(actor.party()))
            .filter(conversation -> policy.accessOf(conversation, actor).canSend())
            .ifPresent(conversation -> events.publish(ChatEvent.typing(conversation, actor.party())));
    }
}
