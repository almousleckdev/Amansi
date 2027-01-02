package com.amansi.promotions.domain;

import org.springframework.modulith.NamedInterface;

import java.util.Set;
import java.util.UUID;

@NamedInterface
public record OrderedDish(UUID productId, Set<UUID> groupIds, int quantity, long unitPrice, long basePrice) {

    public OrderedDish {
        if (quantity < 1 || unitPrice < 0) {
            throw new IllegalArgumentException("a dish is ordered at least once and its price is not negative");
        }
        if (basePrice < 0 || basePrice > unitPrice) {
            throw new IllegalArgumentException("a dish without its options costs no more than with them");
        }
        groupIds = Set.copyOf(groupIds);
    }

    public OrderedDish(UUID productId, Set<UUID> groupIds, int quantity, long unitPrice) {
        this(productId, groupIds, quantity, unitPrice, unitPrice);
    }

    OrderedDish withOneLess() {
        return quantity == 1
            ? new OrderedDish(productId, groupIds, 1, 0) : new OrderedDish(productId, groupIds, quantity - 1, unitPrice, basePrice);
    }

    public long total() {
        return Math.multiplyExact(unitPrice, (long) quantity);
    }
}
