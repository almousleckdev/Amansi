package com.amansi.cartordering.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record OrderProgressView(
    UUID customerId, String businessName, OrderProgressPhase phase, @Nullable Instant readyAt) {
}
