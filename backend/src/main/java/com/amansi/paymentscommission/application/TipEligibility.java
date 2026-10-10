package com.amansi.paymentscommission.application;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record TipEligibility(boolean canTip, @Nullable String reason, @Nullable Instant expiresAt) {

    static TipEligibility allowed(Instant expiresAt) {
        return new TipEligibility(true, null, expiresAt);
    }

    static TipEligibility refused(String reason, @Nullable Instant expiresAt) {
        return new TipEligibility(false, reason, expiresAt);
    }
}
