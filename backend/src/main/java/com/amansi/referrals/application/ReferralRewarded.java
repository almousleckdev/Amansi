package com.amansi.referrals.application;

import com.amansi.referrals.domain.RewardSide;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record ReferralRewarded(UUID referralId, UUID beneficiaryCustomerId, RewardSide side, String couponCode) {
}
