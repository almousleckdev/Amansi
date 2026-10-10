package com.amansi.referrals.interfaces;

import com.amansi.referrals.domain.RewardKind;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.jspecify.annotations.Nullable;

public record RewardPolicyRequest(
    @NotNull Boolean enabled,
    @NotNull RewardKind kind,
    @Positive long value,
    @Nullable @Positive Long maxDiscountMinorUnits,
    @Nullable @Positive Long minimumOrderMinorUnits,
    @Positive int validDays) {
}
