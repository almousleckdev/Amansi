package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

public record VendorOrderDeliveryResponse(
    @Nullable String label, @Nullable String recipientName, @Nullable String recipientPhone, String landmark, @Nullable String street,
    @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails,
    @Nullable String note) {
}
