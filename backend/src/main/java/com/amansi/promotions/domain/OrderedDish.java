package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.Set;
import java.util.UUID;

@NamedInterface
public record OrderedDish(UUID productId, Set<UUID> groupIds, int quantity, long unitPrice) {

    public OrderedDish {
        if (quantity < 1 || unitPrice < 0) {
            throw new IllegalArgumentException("a dish is ordered at least once and its price is not negative");
        }
        groupIds = Set.copyOf(groupIds);
    }

    public long total() {
        return Math.multiplyExact(unitPrice, (long) quantity);
    }
}
