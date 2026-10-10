package com.amansi.referrals.domain;

import java.util.Optional;
import java.util.UUID;

public interface RewardPolicyRepository {

    Optional<RewardPolicy> latestOf(RewardSide side);

    Optional<RewardPolicy> findById(UUID id);

    void lockSide(RewardSide side);

    void insert(RewardPolicy policy);
}
