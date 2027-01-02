package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.domain.LoyaltyProgramme;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record LoyaltyProgrammeResponse(
    boolean active, int visitsNeeded, long minimumMinorUnits, String currency, UUID productId, String dishName,
    @Nullable Instant stoppedAt) {

    static LoyaltyProgrammeResponse from(LoyaltyProgramme programme) {
        return new LoyaltyProgrammeResponse(
            programme.active(), programme.visitsNeeded(), programme.minimum().amountMinorUnits(),
            programme.minimum().currency().name(), programme.dish().productId(), programme.dish().name(),
            programme.stoppedAt());
    }
}
