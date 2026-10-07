package com.amansi.cartordering.domain;

import org.jspecify.annotations.Nullable;

public record DeliveryDetails(
    String landmark,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails,
    @Nullable String note,
    @Nullable String recipientName,
    @Nullable String recipientPhone) {
}
