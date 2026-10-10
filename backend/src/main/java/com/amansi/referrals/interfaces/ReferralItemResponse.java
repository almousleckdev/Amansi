package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReferralItemResponse(
    UUID id,
    @Nullable String friendFirstName,
    String status,
    Instant attachedAt,
    @Nullable Instant qualifiedAt,
    @Nullable Instant rewardedAt,
    @Nullable RewardResponse reward) {
}
