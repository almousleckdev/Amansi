package com.amansi.paymentscommission.domain;

import java.time.Instant;
import java.util.UUID;

public record DriverPayoutAccount(UUID driverId, PayoutProvider provider, String accountReference, Instant updatedAt) {

    public static final int MAX_REFERENCE_LENGTH = 120;

    public DriverPayoutAccount {
        accountReference = accountReference.trim();
        if (accountReference.isEmpty() || accountReference.length() > MAX_REFERENCE_LENGTH) {
            throw new IllegalArgumentException("the account must be 1 to " + MAX_REFERENCE_LENGTH + " characters");
        }
    }
}
