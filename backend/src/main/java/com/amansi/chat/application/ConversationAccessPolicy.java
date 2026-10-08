package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
public class ConversationAccessPolicy {

    private final ConversationRepository conversations;
    private final OrderChatContextProvider orders;

    ConversationAccessPolicy(ConversationRepository conversations, OrderChatContextProvider orders) {
        this.conversations = conversations;
        this.orders = orders;
    }

    public Conversation requireParticipant(UUID conversationId, ChatActor actor) {
        return conversations.findById(conversationId)
            .filter(conversation -> conversation.involves(actor.party()))
            .orElseThrow(() -> new ResourceNotFoundException("conversation not found"));
    }

    public ChatAccess accessOf(Conversation conversation, ChatActor actor) {
        if (!conversation.involves(actor.party())) {
            throw new ResourceNotFoundException("conversation not found");
        }
        if (conversation.kind() == ConversationKind.SUPPORT) {
            return ChatAccess.allowed();
        }
        if (conversation.isRestaurantThread()) {
            var customer = conversation.first().id();
            return orders.activeBetween(customer, conversation.second().id()).isPresent()
                ? ChatAccess.allowed()
                : ChatAccess.ended();
        }
        var context = orders.of(conversation.orderId());
        if (!conversation.isActive() || context.isEmpty() || context.get().ended()) {
            return ChatAccess.ended();
        }
        if (conversation.kind().involvesRider()) {
            var rider = conversation.rider().orElseThrow();
            var assigned = context.get().assignedRiderId();
            if (assigned == null || !assigned.equals(rider.id())) {
                return ChatAccess.riderNotAssigned();
            }
            if (conversation.kind() == ConversationKind.CUSTOMER_RIDER && !context.get().riderHasPickedUp()) {
                return ChatAccess.beforePickup();
            }
        }
        return ChatAccess.allowed();
    }
}
