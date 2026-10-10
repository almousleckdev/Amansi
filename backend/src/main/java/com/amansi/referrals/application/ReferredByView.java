package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import com.amansi.referrals.domain.RewardPolicy;
import org.jspecify.annotations.Nullable;

public record ReferredByView(
    Referral referral, @Nullable String inviterFirstName, @Nullable RewardPolicy inviteeReward, @Nullable RewardView myReward) {
}
