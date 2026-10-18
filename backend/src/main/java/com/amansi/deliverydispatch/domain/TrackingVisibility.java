package com.amansi.deliverydispatch.domain;

import java.util.UUID;

public final class TrackingVisibility {

    private TrackingVisibility() {
    }

    public static boolean isVisibleTo(TrackingAudience audience, DeliveryStatus status) {
        return switch (audience) {
            case CUSTOMER, VENDOR -> status.isInProgress();
        };
    }

    public static boolean mayFollow(TrackingAudience audience, UUID partyId, DeliveryTask task) {
        if (task.driverId() == null || !isVisibleTo(audience, task.status())) {
            return false;
        }
        return switch (audience) {
            case CUSTOMER -> task.customerId().equals(partyId);
            case VENDOR -> task.businessId().equals(partyId);
        };
    }
}
