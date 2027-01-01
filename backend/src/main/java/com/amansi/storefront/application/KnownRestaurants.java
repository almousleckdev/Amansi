package com.amansi.storefront.application;

import com.amansi.cartordering.application.CustomerOrderFacts;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Component
class KnownRestaurants {

    private final SavedRestaurants saved;
    private final CustomerOrderFacts orders;

    KnownRestaurants(SavedRestaurants saved, CustomerOrderFacts orders) {
        this.saved = saved;
        this.orders = orders;
    }

    Set<UUID> of(@Nullable UUID customerId) {
        if (customerId == null) {
            return Set.of();
        }
        return Stream.concat(saved.of(customerId).stream(), orders.restaurantsOrderedFrom(customerId).stream())
            .collect(Collectors.toUnmodifiableSet());
    }
}
