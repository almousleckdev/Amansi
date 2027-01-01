package com.amansi.chat.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ConversationResponse(
    UUID id,
    String kind,
    @Nullable UUID orderId,
    @Nullable String orderReference,
    String status,
    boolean canSend,
    @Nullable String blockedCode,
    @Nullable String blockedMessage,
    ChatPartyResponse counterpart,
    @Nullable MessageResponse lastMessage,
    long unreadCount,
    long lastSequence,
    @Nullable Instant lastMessageAt,
    @Nullable ChatBookingResponse booking) {
}
