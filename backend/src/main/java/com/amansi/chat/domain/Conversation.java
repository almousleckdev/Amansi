package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public final class Conversation {

    private final UUID id;
    private final ConversationKind kind;
    private final @Nullable UUID orderId;
    private final @Nullable String orderReference;
    private final @Nullable UUID businessId;
    private final Party first;
    private final Party second;
    private ConversationStatus status;
    private final long lastSequence;
    private final @Nullable Instant lastMessageAt;
    private final Instant createdAt;
    private @Nullable Instant suspendedAt;

    private Conversation(
            UUID id, ConversationKind kind, @Nullable UUID orderId, @Nullable String orderReference,
            @Nullable UUID businessId, Party first, Party second, ConversationStatus status, long lastSequence,
            @Nullable Instant lastMessageAt, Instant createdAt, @Nullable Instant suspendedAt) {
        this.id = id;
        this.kind = kind;
        this.orderId = orderId;
        this.orderReference = orderReference;
        this.businessId = businessId;
        this.first = first;
        this.second = second;
        this.status = status;
        this.lastSequence = lastSequence;
        this.lastMessageAt = lastMessageAt;
        this.createdAt = createdAt;
        this.suspendedAt = suspendedAt;
    }

    public static Conversation forOrder(
            ConversationKind kind, UUID orderId, String orderReference, UUID businessId, Party one, Party other,
            Instant now) {
        if (!kind.isOrderScoped() || ConversationKind.between(one.role(), other.role()).filter(kind::equals).isEmpty()) {
            throw new IllegalArgumentException("these parties cannot chat about an order as " + kind);
        }
        var ordered = one.role().ordinal() <= other.role().ordinal();
        return new Conversation(
            UUID.randomUUID(), kind, orderId, orderReference, businessId, ordered ? one : other, ordered ? other : one,
            ConversationStatus.ACTIVE, 0, null, now, null);
    }

    public static Conversation restaurantThread(Party customer, Party restaurant, Instant now) {
        if (customer.role() != PartyRole.CUSTOMER || restaurant.role() != PartyRole.VENDOR) {
            throw new IllegalArgumentException("a restaurant thread is between a customer and a restaurant");
        }
        return new Conversation(
            UUID.randomUUID(), ConversationKind.CUSTOMER_VENDOR, null, null, restaurant.id(), customer, restaurant,
            ConversationStatus.ACTIVE, 0, null, now, null);
    }

    public static Conversation support(Party participant, Instant now) {
        if (participant.isSupport()) {
            throw new IllegalArgumentException("support cannot open a support conversation with itself");
        }
        return new Conversation(
            UUID.randomUUID(), ConversationKind.SUPPORT, null, null,
            participant.role() == PartyRole.VENDOR ? participant.id() : null, participant, Party.support(),
            ConversationStatus.ACTIVE, 0, null, now, null);
    }

    public static Conversation reconstitute(
            UUID id, ConversationKind kind, @Nullable UUID orderId, @Nullable String orderReference,
            @Nullable UUID businessId, Party first, Party second, ConversationStatus status, long lastSequence,
            @Nullable Instant lastMessageAt, Instant createdAt, @Nullable Instant suspendedAt) {
        return new Conversation(
            id, kind, orderId, orderReference, businessId, first, second, status, lastSequence, lastMessageAt, createdAt,
            suspendedAt);
    }

    public boolean involves(Party party) {
        return first.equals(party) || second.equals(party);
    }

    public Party counterpartOf(Party party) {
        if (first.equals(party)) {
            return second;
        }
        if (second.equals(party)) {
            return first;
        }
        throw new IllegalArgumentException("this party is not in the conversation");
    }

    public Optional<Party> rider() {
        return Optional.of(first).filter(party -> party.role() == PartyRole.RIDER)
            .or(() -> Optional.of(second).filter(party -> party.role() == PartyRole.RIDER));
    }

    public Optional<Party> participantOutsideSupport() {
        return kind == ConversationKind.SUPPORT ? Optional.of(first) : Optional.empty();
    }

    public boolean isOrderScoped() {
        return orderId != null;
    }

    public boolean isRestaurantThread() {
        return kind == ConversationKind.CUSTOMER_VENDOR && orderId == null;
    }

    public boolean isActive() {
        return status == ConversationStatus.ACTIVE;
    }

    public boolean suspend(Instant now) {
        if (status == ConversationStatus.SUSPENDED) {
            return false;
        }
        status = ConversationStatus.SUSPENDED;
        suspendedAt = now;
        return true;
    }

    public UUID id() {
        return id;
    }

    public ConversationKind kind() {
        return kind;
    }

    public @Nullable UUID orderId() {
        return orderId;
    }

    public @Nullable String orderReference() {
        return orderReference;
    }

    public @Nullable UUID businessId() {
        return businessId;
    }

    public Party first() {
        return first;
    }

    public Party second() {
        return second;
    }

    public ConversationStatus status() {
        return status;
    }

    public long lastSequence() {
        return lastSequence;
    }

    public @Nullable Instant lastMessageAt() {
        return lastMessageAt;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public @Nullable Instant suspendedAt() {
        return suspendedAt;
    }
}
