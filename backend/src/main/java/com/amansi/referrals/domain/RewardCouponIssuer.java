package com.amansi.referrals.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface RewardCouponIssuer {

    IssuedReward issue(UUID beneficiaryCustomerId, UUID referralId, RewardSide side, RewardTerms terms);

    Map<UUID, RewardCouponView> viewsOf(Collection<UUID> couponIds);
}
