package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record AdminReferralResponse(
    UUID id,
    UUID invitationId,
    UUID inviterCustomerId,
    @Nullable String inviterName,
    UUID referredCustomerId,
    @Nullable String referredName,
    String status,
    Instant attachedAt,
    @Nullable Instant registeredAt,
    @Nullable UUID qualifyingOrderId,
    @Nullable Instant qualifiedAt,
    @Nullable Instant rewardedAt,
    @Nullable String rejectionReason,
    List<RewardResponse> rewards) {
}
