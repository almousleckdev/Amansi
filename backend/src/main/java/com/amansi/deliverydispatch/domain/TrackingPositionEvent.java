package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TrackingPositionEvent(
    UUID deliveryId,
    GeoPoint point,
    double accuracyMeters,
    @Nullable Double headingDegrees,
    @Nullable Double speedMetersPerSecond,
    Instant recordedAt) implements TrackingEvent {
}
