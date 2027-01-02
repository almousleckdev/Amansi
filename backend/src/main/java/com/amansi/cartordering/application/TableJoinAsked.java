package com.amansi.cartordering.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record TableJoinAsked(UUID businessId, UUID visitId, int tableNumber, UUID requestId, List<UUID> peopleAtTheTable) {
}
