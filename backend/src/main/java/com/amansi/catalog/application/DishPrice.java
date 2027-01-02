package com.amansi.catalog.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

@NamedInterface
public record DishPrice(UUID productId, String name, long price, @Nullable Instant raisedAt, boolean onSale, Set<UUID> groupIds) {
}
