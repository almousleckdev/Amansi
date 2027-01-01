package com.amansi.chat.application;

import com.amansi.chat.domain.BookingChatContextProvider;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationEvent;
import com.amansi.chat.domain.ConversationEventRepository;
import com.amansi.chat.domain.ConversationEventType;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.chat.domain.Party;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.UUID;

@Component
class RestaurantThreads {

    private final ConversationRepository conversations;
    private final ConversationEventRepository history;
    private final OrderChatContextProvider orders;
    private final BookingChatContextProvider bookings;
    private final Clock clock;

    RestaurantThreads(
            ConversationRepository conversations, ConversationEventRepository history, OrderChatContextProvider orders,
            BookingChatContextProvider bookings, Clock clock) {
        this.conversations = conversations;
        this.history = history;
        this.orders = orders;
        this.bookings = bookings;
        this.clock = clock;
    }

    boolean isOpen(Conversation thread) {
        return isOpenBetween(thread.first().id(), thread.second().id());
    }

    boolean isOpenBetween(UUID customerId, UUID businessId) {
        return orders.activeBetween(customerId, businessId).isPresent()
            || bookings.nextOpenBetween(customerId, businessId).isPresent();
    }

    Conversation between(UUID customerId, UUID businessId) {
        var existing = conversations.findRestaurantThread(customerId, businessId);
        if (existing.isPresent()) {
            return existing.get();
        }
        var now = clock.instant();
        var created = Conversation.restaurantThread(Party.customer(customerId), Party.vendor(businessId), now);
        if (conversations.insertIfAbsent(created)) {
            history.record(ConversationEvent.of(created.id(), ConversationEventType.CREATED, null, now));
            return created;
        }
        return conversations.findRestaurantThread(customerId, businessId).orElse(created);
    }
}
