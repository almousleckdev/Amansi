package com.amansi.referrals.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RewardCouponView(
    UUID couponId,
    String code,
    RewardKind kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    Instant validUntil,
    RewardCouponState state) {
}
