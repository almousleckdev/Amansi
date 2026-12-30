package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderUnanswered(UUID businessId, UUID customerId, UUID orderId, String reference, String businessName) {
}
