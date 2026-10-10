package com.amansi.referrals.domain;

import org.jspecify.annotations.Nullable;

public record RewardTerms(
    boolean enabled,
    RewardKind kind,
    long value,
    @Nullable Long maxDiscountMinorUnits,
    @Nullable Long minimumOrderMinorUnits,
    int validDays) {

    private static final long BASIS_POINTS = 10_000;
    private static final int MAX_VALID_DAYS = 365;

    public RewardTerms {
        if (value <= 0) {
            throw new IllegalArgumentException("the reward value must be positive");
        }
        if (kind == RewardKind.PERCENTAGE && value > BASIS_POINTS) {
            throw new IllegalArgumentException("a percentage reward cannot exceed 100%");
        }
        if (maxDiscountMinorUnits != null && maxDiscountMinorUnits <= 0) {
            throw new IllegalArgumentException("the maximum discount must be positive");
        }
        if (minimumOrderMinorUnits != null && minimumOrderMinorUnits <= 0) {
            throw new IllegalArgumentException("the minimum order must be positive");
        }
        if (validDays < 1 || validDays > MAX_VALID_DAYS) {
            throw new IllegalArgumentException("the reward must be valid for 1 to " + MAX_VALID_DAYS + " days");
        }
    }
}
