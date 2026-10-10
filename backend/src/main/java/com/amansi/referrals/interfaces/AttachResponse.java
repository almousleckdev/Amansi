package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record AttachResponse(
    UUID referralId, String status, @Nullable String inviterFirstName, @Nullable RewardPreviewResponse inviteeReward) {
}
