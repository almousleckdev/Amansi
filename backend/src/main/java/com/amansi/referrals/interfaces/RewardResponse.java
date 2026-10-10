package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record RewardResponse(
    UUID id,
    UUID referralId,
    String side,
    @Nullable String code,
    @Nullable String state,
    @Nullable String kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    @Nullable Instant validUntil,
    Instant issuedAt) {
}
