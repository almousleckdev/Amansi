package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

public record OrderDeliveryResponse(
    double latitude, double longitude, String landmark, @Nullable String label, @Nullable String note,
    long distanceMeters, @Nullable String recipientName, @Nullable String recipientPhone,
    @Nullable String street, @Nullable String neighborhood, @Nullable String city,
    @Nullable String buildingDetails) {
}
