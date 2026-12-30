package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderReachedCustomer(UUID businessId, UUID orderId, String reference) {
}
