package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

public record CouponGift(
    UUID couponId, UUID customerId, GiftReason reason, @Nullable UUID campaignId, long amount, Instant validUntil,
    Instant givenAt, LocalDate givenOn) {
}
