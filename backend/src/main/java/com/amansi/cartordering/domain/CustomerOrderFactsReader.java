package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Set;
import java.util.Optional;
import java.util.UUID;

public interface CustomerOrderFactsReader {

    boolean hasAnyOrder(UUID customerId);

    boolean hasDeliveredOrder(UUID customerId);

    boolean hasPaidOrderInProgress(UUID customerId);

    Optional<Instant> lastDeliveredAt(UUID customerId);

    Set<UUID> businessesDeliveredFrom(UUID customerId);

    Optional<DeliveredOrderFact> earliestDelivered(UUID customerId, long minimumFoodSubtotalMinorUnits);
}
