package com.amansi.paymentscommission.domain;

public record DriverBalance(long earnedMinorUnits, long paidOutMinorUnits, long pendingMinorUnits) {

    public long availableMinorUnits() {
        return earnedMinorUnits - paidOutMinorUnits - pendingMinorUnits;
    }
}
