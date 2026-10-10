package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderChatView(
    UUID orderId, String reference, UUID customerId, UUID businessId, String businessName, boolean paid,
    boolean ended) {
}
