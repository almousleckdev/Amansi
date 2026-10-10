package com.amansi.referrals.domain;

import java.time.Instant;
import java.util.UUID;

public record RewardPolicy(UUID id, RewardSide side, int version, RewardTerms terms, UUID createdBy, Instant createdAt) {

    public static RewardPolicy firstVersion(RewardSide side, RewardTerms terms, UUID adminId, Instant now) {
        return new RewardPolicy(UUID.randomUUID(), side, 1, terms, adminId, now);
    }

    public RewardPolicy next(RewardTerms newTerms, UUID adminId, Instant now) {
        return new RewardPolicy(UUID.randomUUID(), side, version + 1, newTerms, adminId, now);
    }

    public boolean enabled() {
        return terms.enabled();
    }
}
