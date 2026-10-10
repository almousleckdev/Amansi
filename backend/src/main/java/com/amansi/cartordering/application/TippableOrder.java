package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record TippableOrder(
    UUID orderId, UUID customerId, UUID businessId, String businessName, String reference, Instant deliveredAt) {
}
