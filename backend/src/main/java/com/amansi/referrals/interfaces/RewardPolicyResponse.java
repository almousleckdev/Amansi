package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RewardPolicyResponse(
    UUID id,
    String side,
    int version,
    boolean enabled,
    String kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    int validDays,
    UUID createdBy,
    Instant createdAt) {
}
