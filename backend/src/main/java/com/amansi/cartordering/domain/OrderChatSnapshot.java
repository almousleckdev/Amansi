package com.amansi.cartordering.domain;

import java.util.UUID;

public record OrderChatSnapshot(
    UUID orderId, String reference, UUID customerId, UUID businessId, String businessName, OrderStatus status) {

    public boolean isPaid() {
        return status != OrderStatus.PENDING_PAYMENT;
    }

    public boolean isEnded() {
        return status.isFinal();
    }
}
