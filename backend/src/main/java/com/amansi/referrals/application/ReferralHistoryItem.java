package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import org.jspecify.annotations.Nullable;

public record ReferralHistoryItem(Referral referral, @Nullable String friendFirstName, @Nullable RewardView inviterReward) {
}
