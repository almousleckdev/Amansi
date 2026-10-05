package com.amansi.paymentscommission.domain;

public record WithdrawalPolicy(long minimumMinorUnits) {

    public WithdrawalPolicy {
        if (minimumMinorUnits < 1) {
            throw new IllegalArgumentException("the minimum withdrawal must be positive");
        }
    }
}
