package com.amansi.deliverydispatch.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ArrivalProof(
    UUID deliveryTaskId,
    UUID businessId,
    UUID driverId,
    String photoReference,
    @Nullable Long distanceMeters,
    Instant recordedAt) {
}
