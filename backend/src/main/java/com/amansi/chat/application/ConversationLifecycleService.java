package com.amansi.chat.application;

import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.chat.domain.ChatEvent;
import com.amansi.chat.domain.ChatEventPublisher;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationEvent;
import com.amansi.chat.domain.ConversationEventRepository;
import com.amansi.chat.domain.ConversationEventType;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.platform.transaction.AfterCommit;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class ConversationLifecycleService {

    static final String ORDER_ENDED = "ORDER_ENDED";

    private final ConversationRepository conversations;
    private final ConversationEventRepository history;
    private final OrderChatContextProvider orders;
    private final RestaurantThreads threads;
    private final ChatEventPublisher events;
    private final AfterCommit afterCommit;
    private final Clock clock;

    ConversationLifecycleService(
            ConversationRepository conversations, ConversationEventRepository history, OrderChatContextProvider orders,
            RestaurantThreads threads, ChatEventPublisher events, AfterCommit afterCommit, Clock clock) {
        this.conversations = conversations;
        this.history = history;
        this.orders = orders;
        this.threads = threads;
        this.events = events;
        this.afterCommit = afterCommit;
        this.clock = clock;
    }

    @Transactional
    public Conversation reconcile(Conversation conversation) {
        if (!conversation.isOrderScoped() || !conversation.isActive()) {
            return conversation;
        }
        var ended = orders.of(conversation.orderId()).map(context -> context.ended()).orElse(true);
        if (!ended) {
            return conversation;
        }
        suspend(conversation.id());
        return conversations.findById(conversation.id()).orElse(conversation);
    }

    @ApplicationModuleListener
    void on(OrderStatusChanged event) {
        if (!event.status().isFinal()) {
            return;
        }
        var now = clock.instant();
        conversations.suspendActiveOfOrderReference(event.reference(), now).forEach(conversation -> {
            history.record(ConversationEvent.of(conversation.id(), ConversationEventType.SUSPENDED, ORDER_ENDED, now));
            events.publish(ChatEvent.ended(conversation));
        });
        conversations.findRestaurantThreadsOfCustomer(event.customerId()).stream()
            .filter(thread -> !threads.isOpen(thread))
            .forEach(thread -> events.publish(ChatEvent.ended(thread)));
    }

    private void suspend(UUID conversationId) {
        var now = clock.instant();
        if (conversations.suspend(conversationId, now)) {
            history.record(ConversationEvent.of(conversationId, ConversationEventType.SUSPENDED, ORDER_ENDED, now));
            conversations.findById(conversationId).ifPresent(updated ->
                afterCommit.run(() -> events.publish(ChatEvent.ended(updated))));
        }
    }
}
