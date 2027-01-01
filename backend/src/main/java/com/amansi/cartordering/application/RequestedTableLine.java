package com.amansi.cartordering.application;

import java.util.Set;
import java.util.UUID;

public record RequestedTableLine(UUID productId, Set<UUID> optionIds, int quantity) {
}
