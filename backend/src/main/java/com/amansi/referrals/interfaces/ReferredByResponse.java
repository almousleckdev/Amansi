package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReferredByResponse(
    UUID referralId,
    String status,
    @Nullable String inviterFirstName,
    Instant attachedAt,
    @Nullable RewardPreviewResponse inviteeReward,
    @Nullable RewardResponse myReward) {
}
