package com.amansi.deliverydispatch.domain;

import java.time.Instant;
import java.util.UUID;

public record TrackingEndedEvent(UUID deliveryId, TrackingEndReason reason, Instant occurredAt) implements TrackingEvent {
}
