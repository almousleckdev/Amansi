package com.amansi.chat.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record OrderChatContext(
    UUID orderId,
    String reference,
    UUID customerId,
    UUID businessId,
    String businessName,
    boolean paid,
    boolean ended,
    @Nullable UUID assignedRiderId,
    boolean riderHasPickedUp) {
}
