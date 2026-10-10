package com.amansi.referrals.application;

import com.amansi.referrals.domain.ReferralReward;
import com.amansi.referrals.domain.RewardCouponView;
import org.jspecify.annotations.Nullable;

public record RewardView(ReferralReward reward, @Nullable RewardCouponView coupon) {
}
