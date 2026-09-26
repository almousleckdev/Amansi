package com.amansi.cartordering.application;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DeliveryChoice(
    @Nullable UUID addressId,
    @Nullable Double latitude,
    @Nullable Double longitude,
    @Nullable String landmark,
    @Nullable String label,
    @Nullable String deliveryNote) {
}
