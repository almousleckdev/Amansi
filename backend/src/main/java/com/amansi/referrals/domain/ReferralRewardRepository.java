package com.amansi.referrals.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReferralRewardRepository {

    boolean insert(ReferralReward reward);

    Optional<ReferralReward> findOf(UUID referralId, RewardSide side);

    List<ReferralReward> findOfReferrals(java.util.Collection<UUID> referralIds);

    List<ReferralReward> findOfBeneficiary(UUID beneficiaryCustomerId);
}
