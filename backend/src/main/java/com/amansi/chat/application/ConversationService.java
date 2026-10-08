package com.amansi.chat.application;

import com.amansi.chat.domain.ChatActor;
import com.amansi.chat.domain.Conversation;
import com.amansi.chat.domain.ConversationEvent;
import com.amansi.chat.domain.ConversationEventRepository;
import com.amansi.chat.domain.ConversationEventType;
import com.amansi.chat.domain.ConversationKind;
import com.amansi.chat.domain.ConversationRepository;
import com.amansi.chat.domain.OrderChatContext;
import com.amansi.chat.domain.OrderChatContextProvider;
import com.amansi.chat.domain.ParticipantStateRepository;
import com.amansi.chat.domain.Party;
import com.amansi.chat.domain.PartyRole;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class ConversationService {

    private static final int LIST_LIMIT = 200;

    private final ConversationRepository conversations;
    private final ConversationEventRepository history;
    private final OrderChatContextProvider orders;
    private final ConversationAccessPolicy policy;
    private final ConversationLifecycleService lifecycle;
    private final ParticipantStateRepository states;
    private final ConversationViewAssembler assembler;
    private final Clock clock;

    ConversationService(
            ConversationRepository conversations, ConversationEventRepository history, OrderChatContextProvider orders,
            ConversationAccessPolicy policy, ConversationLifecycleService lifecycle, ConversationViewAssembler assembler,
            ParticipantStateRepository states, Clock clock) {
        this.conversations = conversations;
        this.history = history;
        this.orders = orders;
        this.policy = policy;
        this.lifecycle = lifecycle;
        this.states = states;
        this.assembler = assembler;
        this.clock = clock;
    }

    @Transactional
    public List<ConversationView> list(ChatActor actor) {
        ensureOrderConversations(actor);
        ensureSupportConversation(actor);
        var current = conversations.findOfParty(actor.party(), LIST_LIMIT).stream().map(lifecycle::reconcile).toList();
        var sorted = new ArrayList<>(assembler.assemble(actor, current));
        sorted.sort(Comparator.comparing((ConversationView view) -> view.conversation().kind() != ConversationKind.SUPPORT)
            .thenComparing(view -> view.conversation().lastMessageAt(), Comparator.nullsLast(Comparator.reverseOrder()))
            .thenComparing(view -> view.conversation().createdAt(), Comparator.reverseOrder()));
        return sorted;
    }

    @Transactional
    public ConversationView get(ChatActor actor, UUID conversationId) {
        var conversation = lifecycle.reconcile(policy.requireParticipant(conversationId, actor));
        return assembler.assemble(actor, List.of(conversation)).get(0);
    }

    @Transactional
    public ConversationView openRestaurant(ChatActor actor, UUID businessId) {
        if (actor.party().role() != PartyRole.CUSTOMER) {
            throw new ResourceNotFoundException("restaurant not found");
        }
        var existing = conversations.findRestaurantThread(actor.party().id(), businessId);
        if (existing.isPresent()) {
            return get(actor, existing.get().id());
        }
        if (orders.activeBetween(actor.party().id(), businessId).isEmpty()) {
            throw new ChatNoOrderWithRestaurantException();
        }
        var created = createRestaurantThreadIfAbsent(actor.party(), Party.vendor(businessId));
        return assembler.assemble(actor, List.of(created)).get(0);
    }

    @Transactional
    public void hide(ChatActor actor, UUID conversationId) {
        var conversation = policy.requireParticipant(conversationId, actor);
        if (conversation.kind() == ConversationKind.SUPPORT) {
            throw new ChatSupportNotDeletableException();
        }
        var now = clock.instant();
        states.clear(conversationId, actor.party(), conversation.lastSequence(), now);
        history.record(ConversationEvent.of(
            conversationId, ConversationEventType.HIDDEN, actor.party().role() + ":" + actor.party().id(), now));
    }

    @Transactional
    public ConversationView open(ChatActor actor, UUID orderId, PartyRole with) {
        var kind = ConversationKind.between(actor.party().role(), with)
            .orElseThrow(() -> new IllegalArgumentException("these two cannot chat about an order"));
        var context = orders.of(orderId)
            .filter(order -> isInvolved(actor.party(), order))
            .orElseThrow(() -> new ResourceNotFoundException("order not found"));
        var counterpart = counterpartOf(with, context);
        if (kind == ConversationKind.CUSTOMER_VENDOR) {
            return openRestaurantThreadFor(actor, context);
        }
        var existing = conversations.findOfOrder(orderId, kind, actor.party(), counterpart);
        if (existing.isPresent()) {
            return get(actor, existing.get().id());
        }
        if (!context.paid()) {
            throw new ChatOrderNotOpenException();
        }
        if (context.ended()) {
            throw new ChatEndedException();
        }
        var created = createIfAbsent(kind, context, actor.party(), counterpart);
        return assembler.assemble(actor, List.of(created)).get(0);
    }

    private ConversationView openRestaurantThreadFor(ChatActor actor, OrderChatContext context) {
        var customer = Party.customer(context.customerId());
        var existing = conversations.findRestaurantThread(context.customerId(), context.businessId());
        if (existing.isPresent()) {
            return get(actor, existing.get().id());
        }
        if (!context.paid()) {
            throw new ChatOrderNotOpenException();
        }
        if (context.ended()) {
            throw new ChatEndedException();
        }
        var created = createRestaurantThreadIfAbsent(customer, Party.vendor(context.businessId()));
        return assembler.assemble(actor, List.of(created)).get(0);
    }

    private Conversation createRestaurantThreadIfAbsent(Party customer, Party restaurant) {
        var existing = conversations.findRestaurantThread(customer.id(), restaurant.id());
        if (existing.isPresent()) {
            return existing.get();
        }
        var now = clock.instant();
        var created = Conversation.restaurantThread(customer, restaurant, now);
        if (conversations.insertIfAbsent(created)) {
            history.record(ConversationEvent.of(created.id(), ConversationEventType.CREATED, null, now));
            return created;
        }
        return conversations.findRestaurantThread(customer.id(), restaurant.id()).orElse(created);
    }

    private void ensureOrderConversations(ChatActor actor) {
        switch (actor.party().role()) {
            case CUSTOMER -> orders.activeOfCustomer(actor.party().id()).forEach(order -> {
                createRestaurantThreadIfAbsent(actor.party(), Party.vendor(order.businessId()));
                ensureRiderConversation(ConversationKind.CUSTOMER_RIDER, order, actor.party());
            });
            case VENDOR -> orders.activeOfBusiness(actor.party().id()).forEach(order -> {
                createRestaurantThreadIfAbsent(Party.customer(order.customerId()), actor.party());
                ensureRiderConversation(ConversationKind.VENDOR_RIDER, order, actor.party());
            });
            case RIDER -> orders.activeOfRider(actor.party().id()).ifPresent(order -> {
                createIfAbsent(ConversationKind.VENDOR_RIDER, order, actor.party(), Party.vendor(order.businessId()));
                createIfAbsent(ConversationKind.CUSTOMER_RIDER, order, actor.party(), Party.customer(order.customerId()));
            });
            case SUPPORT -> {
            }
        }
    }

    private void ensureRiderConversation(ConversationKind kind, OrderChatContext order, Party mine) {
        if (order.assignedRiderId() != null) {
            createIfAbsent(kind, order, mine, Party.rider(order.assignedRiderId()));
        }
    }

    private void ensureSupportConversation(ChatActor actor) {
        if (actor.party().isSupport() || conversations.findSupportOf(actor.party()).isPresent()) {
            return;
        }
        var support = Conversation.support(actor.party(), clock.instant());
        if (conversations.insertIfAbsent(support)) {
            history.record(ConversationEvent.of(support.id(), ConversationEventType.CREATED, null, clock.instant()));
        }
    }

    private Conversation createIfAbsent(ConversationKind kind, OrderChatContext order, Party mine, Party other) {
        var existing = conversations.findOfOrder(order.orderId(), kind, mine, other);
        if (existing.isPresent()) {
            return existing.get();
        }
        var now = clock.instant();
        var created = Conversation.forOrder(kind, order.orderId(), order.reference(), order.businessId(), mine, other, now);
        if (conversations.insertIfAbsent(created)) {
            history.record(ConversationEvent.of(created.id(), ConversationEventType.CREATED, null, now));
            return created;
        }
        return conversations.findOfOrder(order.orderId(), kind, mine, other).orElse(created);
    }

    private static boolean isInvolved(Party party, OrderChatContext order) {
        return switch (party.role()) {
            case CUSTOMER -> party.id().equals(order.customerId());
            case VENDOR -> party.id().equals(order.businessId());
            case RIDER -> party.id().equals(order.assignedRiderId());
            case SUPPORT -> false;
        };
    }

    private static Party counterpartOf(PartyRole with, OrderChatContext order) {
        return switch (with) {
            case CUSTOMER -> Party.customer(order.customerId());
            case VENDOR -> Party.vendor(order.businessId());
            case RIDER -> {
                if (order.assignedRiderId() == null) {
                    throw new RiderNotAssignedException();
                }
                yield Party.rider(order.assignedRiderId());
            }
            case SUPPORT -> throw new IllegalArgumentException("support is not part of an order conversation");
        };
    }
}
