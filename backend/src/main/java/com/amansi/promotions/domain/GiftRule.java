package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record GiftRule(GiftReason reason, boolean enabled, @Nullable GiftTerms terms, @Nullable Integer validDays) {

    private static final int MAX_VALID_DAYS = 365;

    public GiftRule {
        if (reason == GiftReason.CAMPAIGN) {
            throw new IllegalArgumentException("a campaign carries its own coupon");
        }
        if ((terms == null) != (validDays == null)) {
            throw new IllegalArgumentException("give the amount, the minimum order and the days together");
        }
        if (validDays != null && (validDays < 1 || validDays > MAX_VALID_DAYS)) {
            throw new IllegalArgumentException("a coupon is valid for 1 to 365 days");
        }
        if (enabled && terms == null) {
            throw new IllegalArgumentException("choose the amount, the minimum order and the days before switching this on");
        }
    }
}
