package com.amansi.catalog.application;

import org.springframework.modulith.NamedInterface;

import java.util.Set;
import java.util.UUID;

@NamedInterface
public record DishPriceRaiseRequested(UUID businessId, UUID productId, Set<UUID> groupIds) {
}
