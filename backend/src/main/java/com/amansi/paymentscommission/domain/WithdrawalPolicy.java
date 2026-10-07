package com.amansi.paymentscommission.domain;

import java.time.Duration;

public record WithdrawalPolicy(long minimumMinorUnits, Duration payoutAccountCooldown) {

    public WithdrawalPolicy {
        if (minimumMinorUnits < 1) {
            throw new IllegalArgumentException("the minimum withdrawal must be positive");
        }
        if (payoutAccountCooldown.isNegative()) {
            throw new IllegalArgumentException("the payout account cooldown cannot be negative");
        }
    }
}
