package com.amansi.referrals.application;

import com.amansi.referrals.domain.Referral;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record AdminReferralView(Referral referral, @Nullable String inviterName, @Nullable String referredName, List<RewardView> rewards) {
}
