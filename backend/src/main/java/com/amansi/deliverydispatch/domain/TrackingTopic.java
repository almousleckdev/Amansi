package com.amansi.deliverydispatch.domain;

import java.util.Optional;
import java.util.UUID;

public final class TrackingTopic {

    public static final String PREFIX = "/topic/tracking.delivery.";

    private TrackingTopic() {
    }

    public static String of(UUID deliveryId) {
        return PREFIX + deliveryId;
    }

    public static Optional<UUID> deliveryIdOf(String destination) {
        if (!destination.startsWith(PREFIX)) {
            return Optional.empty();
        }
        try {
            var deliveryId = UUID.fromString(destination.substring(PREFIX.length()));
            return of(deliveryId).equals(destination) ? Optional.of(deliveryId) : Optional.empty();
        } catch (IllegalArgumentException malformed) {
            return Optional.empty();
        }
    }
}
