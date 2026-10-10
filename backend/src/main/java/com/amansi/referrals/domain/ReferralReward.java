package com.amansi.referrals.domain;

import java.time.Instant;
import java.util.UUID;

public record ReferralReward(
    UUID id, UUID referralId, RewardSide side, UUID beneficiaryCustomerId, UUID couponId, UUID policyId, Instant issuedAt) {
}
