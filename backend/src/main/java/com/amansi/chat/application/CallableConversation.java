package com.amansi.chat.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CallableConversation(UUID conversationId, String orderReference, UUID customerId, UUID riderId) {
}
