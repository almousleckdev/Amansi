package com.amansi.catalog.application;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.Set;
import java.util.UUID;

@NamedInterface
public record PublicDish(UUID businessId, UUID id, String name, Money price, @Nullable String imageUrl, Set<UUID> groupIds) {
}
