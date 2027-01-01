package com.amansi.promotions.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Instant;
import java.util.UUID;

@NamedInterface
public record DishOffer(
    UUID locationId, UUID productId, UUID promotionId, long price, long saving, String kind, long value, Instant until,
    @Nullable UUID feastId) {
}
