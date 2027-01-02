package com.amansi.loyalty.interfaces;

import com.amansi.loyalty.application.ProgrammeChange;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record LoyaltyProgrammeRequest(
    @NotNull Boolean active, @NotNull @Min(5) @Max(20) Integer visitsNeeded,
    @NotNull @Min(0) @Max(1_000_000) Long minimumMinorUnits, @NotNull UUID productId) {

    ProgrammeChange toChange() {
        return new ProgrammeChange(active, visitsNeeded, minimumMinorUnits, productId);
    }
}
