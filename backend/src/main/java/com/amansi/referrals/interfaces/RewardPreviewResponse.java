package com.amansi.referrals.interfaces;

import org.jspecify.annotations.Nullable;

public record RewardPreviewResponse(
    String kind, long value, @Nullable Long maxDiscountMinorUnits, @Nullable Long minimumOrderMinorUnits, int validDays) {
}
