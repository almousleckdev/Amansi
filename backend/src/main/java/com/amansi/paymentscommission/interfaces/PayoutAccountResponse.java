package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.DriverPayoutAccount;

import java.time.Instant;

public record PayoutAccountResponse(String provider, String accountReference, Instant updatedAt) {

    static PayoutAccountResponse from(DriverPayoutAccount account) {
        return new PayoutAccountResponse(account.provider().name(), account.accountReference(), account.updatedAt());
    }
}
