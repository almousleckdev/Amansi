package com.amansi.cartordering.domain;

import java.util.Optional;
import java.util.UUID;

public interface CustomerOrderFactsReader {

    boolean hasAnyOrder(UUID customerId);

    boolean hasDeliveredOrder(UUID customerId);

    boolean hasPaidOrderInProgress(UUID customerId);

    Optional<DeliveredOrderFact> earliestDelivered(UUID customerId, long minimumFoodSubtotalMinorUnits);
}
