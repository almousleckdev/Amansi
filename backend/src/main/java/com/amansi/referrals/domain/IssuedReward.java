package com.amansi.referrals.domain;

import java.time.Instant;
import java.util.UUID;

public record IssuedReward(UUID couponId, String code, Instant validUntil) {
}
