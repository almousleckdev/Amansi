package com.amansi.deliverydispatch.domain;

import java.util.Optional;

public enum TrackingEndReason {
    DELIVERED,
    CANCELLED;

    public static Optional<TrackingEndReason> of(DeliveryStatus status) {
        return switch (status) {
            case DELIVERED -> Optional.of(DELIVERED);
            case CANCELLED -> Optional.of(CANCELLED);
            default -> Optional.empty();
        };
    }
}
