package com.amansi.deliverydispatch.domain;

import java.time.Instant;
import java.util.UUID;

public record TrackingStatusEvent(UUID deliveryId, DeliveryStatus status, Instant occurredAt) implements TrackingEvent {
}
