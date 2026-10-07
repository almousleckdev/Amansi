package com.amansi.vendormanagement.domain;

import java.time.Duration;

public record SubscriptionPolicy(long monthlyFee, int graceDays, int firstPeriodMonths) {

    public SubscriptionPolicy {
        if (monthlyFee <= 0 || graceDays < 0 || firstPeriodMonths < 0) {
            throw new IllegalArgumentException("invalid subscription policy");
        }
    }

    public Duration grace() {
        return Duration.ofDays(graceDays);
    }
}
