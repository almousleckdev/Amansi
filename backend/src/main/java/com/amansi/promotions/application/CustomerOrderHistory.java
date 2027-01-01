package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
public interface CustomerOrderHistory {

    boolean hasPaidOrderInProgress(UUID customerId);

    Optional<Instant> lastDeliveredAt(UUID customerId);
}
