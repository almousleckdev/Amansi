package com.amansi.promotions.interfaces;

import jakarta.validation.Valid;
import java.util.UUID;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.CampaignDetails;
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
    @NotNull Instant validUntil,
    @Nullable @Size(max = 60) String headline,
    @Nullable UUID feastId,
    @Nullable @Valid GiftTermsRequest coupon) {

    public CampaignDetails toDetails(PromotionOwner owner) {
        var fromNaddina = owner == PromotionOwner.PLATFORM;
        return new CampaignDetails(
            name, objective, budget, new OfferWindow(validFrom, validUntil), fromNaddina ? headline : null, fromNaddina ? feastId : null,
            fromNaddina && coupon != null ? coupon.toTerms() : null);
    }
}
