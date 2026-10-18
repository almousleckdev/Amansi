package com.amansi.deliverydispatch.infrastructure;

import com.fasterxml.jackson.annotation.JsonInclude;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

@JsonInclude(JsonInclude.Include.NON_NULL)
record TrackingEventPayload(
    String type,
    UUID deliveryId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable Double accuracyMeters,
    @Nullable Double headingDegrees,
    @Nullable Double speedMetersPerSecond,
    @Nullable Instant recordedAt,
    @Nullable String status,
    @Nullable String reason,
    @Nullable Instant occurredAt) {
}
