package com.amansi.referrals.application;

import com.amansi.referrals.domain.ReferralSettings;
import com.amansi.referrals.domain.RewardPolicy;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record InvitationOverview(
    boolean unlocked,
    @Nullable InvitationView invitation,
    @Nullable Instant nextInvitationAt,
    ReferralSettings settings,
    @Nullable RewardPolicy inviterReward,
    @Nullable RewardPolicy inviteeReward) {
}
