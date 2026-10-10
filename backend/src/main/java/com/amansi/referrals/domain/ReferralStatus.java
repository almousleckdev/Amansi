package com.amansi.referrals.domain;

import java.util.Set;

public enum ReferralStatus {
    PENDING,
    REGISTERED,
    QUALIFIED,
    REWARDED,
    REJECTED,
    EXPIRED;

    private static final Set<ReferralStatus> TAKING_A_SLOT = Set.of(PENDING, REGISTERED, QUALIFIED, REWARDED);
    private static final Set<ReferralStatus> STILL_OPEN = Set.of(PENDING, REGISTERED, QUALIFIED);

    public boolean takesASlot() {
        return TAKING_A_SLOT.contains(this);
    }

    public boolean isOpen() {
        return STILL_OPEN.contains(this);
    }
}
