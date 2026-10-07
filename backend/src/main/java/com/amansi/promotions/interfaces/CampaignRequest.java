package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.OfferWindow;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record CampaignRequest(
    @NotBlank @Size(max = 120) String name,
    @Nullable @Size(max = 500) String objective,
    @Nullable @Positive Long budget,
    @NotNull Instant validFrom,
    @NotNull Instant validUntil) {

    public OfferWindow window() {
        return new OfferWindow(validFrom, validUntil);
    }
}
