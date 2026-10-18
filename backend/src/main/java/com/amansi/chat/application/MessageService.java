package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.ChatImageRepository;
import com.amansi.chat.domain.ChatPresence;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.Message;
import com.amansi.chat.domain.MessageKind;
import com.amansi.chat.domain.MessageRepository;
import com.amansi.chat.domain.OrderChatContext;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.chat.domain.ParticipantStateRepository;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.transaction.AfterCommit;
import com.amansi.sharedkernel.RateLimiter;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

@Service
public class MessageService {

    public static final int MAX_PAGE_SIZE = 50;
    static final int SENDS_PER_MINUTE = 30;

    private final ConversationRepository conversations;
    private final MessageRepository messages;
    private final ParticipantStateRepository states;
    private final OrderChatContextProvider orders;
    private final ChatImageRepository images;
    private final ConversationAccessPolicy policy;
    private final ConversationLifecycleService lifecycle;
    private final MessageViewFactory views;
    private final ChatEventPublisher events;
    private final ChatPresence presence;
    private final ChatOfflinePusher pusher;
    private final AfterCommit afterCommit;
    private final RateLimiter rateLimiter;
    private final TransactionTemplate transaction;
    private final Clock clock;

    MessageService(
            ConversationRepository conversations, MessageRepository messages, ParticipantStateRepository states,
            OrderChatContextProvider orders, ChatImageRepository images, ConversationAccessPolicy policy, ConversationLifecycleService lifecycle,
            MessageViewFactory views, ChatEventPublisher events, ChatPresence presence, ChatOfflinePusher pusher,
            AfterCommit afterCommit, RateLimiter rateLimiter, TransactionTemplate transaction, Clock clock) {
        this.conversations = conversations;
        this.messages = messages;
        this.states = states;
        this.orders = orders;
        this.images = images;
        this.policy = policy;
        this.lifecycle = lifecycle;
        this.views = views;
        this.events = events;
        this.presence = presence;
        this.pusher = pusher;
        this.afterCommit = afterCommit;
        this.rateLimiter = rateLimiter;
        this.transaction = transaction;
        this.clock = clock;
    }

    public SendResult send(ChatActor actor, UUID conversationId, SendCommand command) {
        var existing = messages.findByClientMessageId(conversationId, actor.party(), command.clientMessageId());
        if (existing.isPresent()) {
            var conversation = policy.requireParticipant(conversationId, actor);
            return new SendResult(views.viewsOf(conversation, actor, List.of(existing.get())).get(0), true);
        }
        requireWithinRateLimit(actor);
        var conversation = lifecycle.reconcile(policy.requireParticipant(conversationId, actor));
        var access = policy.accessOf(conversation, actor);
        if (!access.canSend()) {
            throw access.refusal();
        }
        return transaction.execute(status -> persist(actor, conversationId, command));
    }

    @Transactional
    public MessagePageView history(ChatActor actor, UUID conversationId, Long before, Long after, int limit) {
        var conversation = policy.requireParticipant(conversationId, actor);
        var size = Math.max(1, Math.min(limit, MAX_PAGE_SIZE));
        var cleared = states.stateOf(conversationId, actor.party()).clearedThroughSequence();
        List<Message> page;
        boolean hasMore;
        if (after != null) {
            var fetched = messages.after(conversationId, Math.max(after, cleared), size + 1);
            hasMore = fetched.size() > size;
            page = hasMore ? fetched.subList(0, size) : fetched;
        } else {
            var fetched = new ArrayList<>(messages.before(conversationId, before == null ? Long.MAX_VALUE : before, cleared, size + 1));
            hasMore = fetched.size() > size;
            page = new ArrayList<>(hasMore ? fetched.subList(0, size) : fetched);
            Collections.reverse(page);
        }
        confirmDelivery(conversation, actor, page);
        return new MessagePageView(views.viewsOf(conversation, actor, page), hasMore);
    }

    @Transactional
    public void markRead(ChatActor actor, UUID conversationId, long upToSequence) {
        var conversation = policy.requireParticipant(conversationId, actor);
        var sequence = Math.min(upToSequence, conversation.lastSequence());
        if (sequence > 0 && states.advanceRead(conversationId, actor.party(), sequence)) {
            afterCommit.run(() -> events.publish(ChatEvent.read(conversation, actor.party(), sequence)));
        }
    }

    @Transactional(readOnly = true)
    public long unreadTotal(ChatActor actor) {
        return states.totalUnread(actor.party());
    }

    private SendResult persist(ChatActor actor, UUID conversationId, SendCommand command) {
        var conversation = conversations.findByIdForUpdate(conversationId)
            .filter(found -> found.involves(actor.party()))
            .orElseThrow(() -> new ResourceNotFoundException("conversation not found"));
        var duplicate = messages.findByClientMessageId(conversationId, actor.party(), command.clientMessageId());
        if (duplicate.isPresent()) {
            return new SendResult(views.viewsOf(conversation, actor, List.of(duplicate.get())).get(0), true);
        }
        if (!conversation.isActive() || (conversation.isRestaurantThread()
                && orders.activeBetween(conversation.first().id(), conversation.second().id()).isEmpty())) {
            throw new ChatEndedException();
        }
        var now = clock.instant();
        var imageUrl = imageUrlOf(actor, conversation, command, now);
        var sequence = conversations.allocateSequence(conversationId, now);
        var about = conversation.isRestaurantThread()
            ? orders.activeBetween(conversation.first().id(), conversation.second().id())
            : java.util.Optional.<OrderChatContext>empty();
        var message = new Message(
            UUID.randomUUID(), conversationId, sequence, actor.party(), actor.accountId(), command.clientMessageId(),
            command.kind(), bodyOf(command), imageUrl, now, about.map(OrderChatContext::orderId).orElse(null),
            about.map(OrderChatContext::reference).orElse(null));
        messages.insert(message);
        states.advanceRead(conversationId, actor.party(), sequence);
        var recipient = conversation.counterpartOf(actor.party());
        var delivered = !recipient.isSupport() && presence.isOnline(recipient)
            && states.advanceDelivered(conversationId, recipient, sequence);
        afterCommit.run(() -> {
            events.publish(ChatEvent.message(conversation, message));
            if (delivered) {
                events.publish(ChatEvent.delivered(conversation, recipient, sequence));
            }
            pusher.pushIfOffline(conversation, message);
        });
        return new SendResult(views.viewsOf(conversation, actor, List.of(message)).get(0), false);
    }

    private @Nullable String imageUrlOf(ChatActor actor, Conversation conversation, SendCommand command, Instant now) {
        if (command.kind() != MessageKind.IMAGE) {
            return null;
        }
        if (command.imageId() == null) {
            throw new IllegalArgumentException("an image message needs an uploaded image");
        }
        return images.consume(command.imageId(), conversation.id(), actor.party(), now)
            .orElseThrow(() -> new IllegalArgumentException("this image is unknown or was already sent"))
            .url();
    }

    private static @Nullable String bodyOf(SendCommand command) {
        var body = command.body() == null ? null : command.body().strip();
        if (command.kind() == MessageKind.TEXT && (body == null || body.isEmpty())) {
            throw new IllegalArgumentException("the message is empty");
        }
        if (body != null && body.length() > Message.MAX_BODY_LENGTH) {
            throw new IllegalArgumentException("a message can be at most " + Message.MAX_BODY_LENGTH + " characters");
        }
        return body == null || body.isEmpty() ? null : body;
    }

    private void confirmDelivery(Conversation conversation, ChatActor actor, List<Message> page) {
        page.stream().filter(message -> !message.sender().equals(actor.party())).mapToLong(Message::sequence).max()
            .ifPresent(highest -> {
                if (states.advanceDelivered(conversation.id(), actor.party(), highest)) {
                    afterCommit.run(() -> events.publish(ChatEvent.delivered(conversation, actor.party(), highest)));
                }
            });
    }

    private void requireWithinRateLimit(ChatActor actor) {
        var key = "chat:send:" + actor.party().role() + ":" + actor.party().id() + ":" + actor.accountId();
        if (!rateLimiter.allowRequest(key, SENDS_PER_MINUTE, Duration.ofMinutes(1))) {
            throw new RateLimitedException("you are sending messages too fast, please wait a moment");
        }
    }
}
