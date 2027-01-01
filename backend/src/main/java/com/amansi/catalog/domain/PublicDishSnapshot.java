package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.Set;
import java.util.UUID;

public record PublicDishSnapshot(UUID businessId, UUID id, String name, Money price, @Nullable String imageUrl, Set<UUID> groupIds) {
}
