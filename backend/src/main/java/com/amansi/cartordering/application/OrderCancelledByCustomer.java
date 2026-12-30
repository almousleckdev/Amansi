package com.amansi.cartordering.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record OrderCancelledByCustomer(UUID businessId, @Nullable UUID orderId, String reference, String reason) {
}
