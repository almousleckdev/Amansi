package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record InvitationOverviewResponse(
    boolean unlocked,
    @Nullable InvitationResponse invitation,
    @Nullable Instant nextInvitationAt,
    InvitationLimitsResponse limits,
    @Nullable RewardPreviewResponse inviterReward,
    @Nullable RewardPreviewResponse inviteeReward) {
}
