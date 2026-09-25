package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

public final class OrderingEligibility {

    private OrderingEligibility() {
    }

    public static @Nullable CannotOrderReason blockedBy(
            BusinessStatus businessStatus, LocationAvailability availability, int deliveryRadiusMeters,
            @Nullable Double distanceMeters) {
        if (businessStatus != BusinessStatus.ACTIVE) {
            return CannotOrderReason.BUSINESS_NOT_ACTIVE;
        }
        return switch (availability) {
            case CLOSED -> CannotOrderReason.LOCATION_CLOSED;
            case TEMPORARILY_UNAVAILABLE -> CannotOrderReason.LOCATION_TEMPORARILY_UNAVAILABLE;
            case OUTSIDE_OPENING_HOURS -> CannotOrderReason.OUTSIDE_OPENING_HOURS;
            case OPEN -> distanceMeters != null && !isDeliverable(deliveryRadiusMeters, distanceMeters)
                ? CannotOrderReason.OUTSIDE_DELIVERY_AREA
                : null;
        };
    }

    public static boolean isDeliverable(int deliveryRadiusMeters, double distanceMeters) {
        return distanceMeters <= deliveryRadiusMeters;
    }
}
