package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.DiscountTerms;
import com.amansi.promotions.domain.Funding;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferWindow;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionScope;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PromotionRequest(
    @Nullable UUID campaignId,
    @NotBlank @Size(max = 120) String name,
    @Nullable @Size(max = 500) String description,
    @Nullable PromotionScope scope,
    @Nullable List<UUID> locationIds,
    @Nullable PromotionAudience audience,
    @NotNull DiscountTarget target,
    @NotNull DiscountKind kind,
    @Positive long value,
    @Nullable @Positive Long maxDiscount,
    @Nullable @Positive Long minimumOrder,
    @Nullable FundingParty funding,
    @Nullable Integer platformShareBasisPoints,
    @Nullable @Positive Integer perCustomerLimit,
    @Nullable @Positive Integer totalUsageLimit,
    @Nullable @Positive Long totalBudget,
    @NotNull Instant validFrom,
    @NotNull Instant validUntil,
    @Nullable Integer priority) {

    public PromotionDetails toDetails(PromotionOwner owner) {
        var vendor = owner == PromotionOwner.VENDOR;
        return new PromotionDetails(
            campaignId, name, description, scope != null ? scope : vendor ? PromotionScope.BUSINESS : PromotionScope.PLATFORM_WIDE,
            locationIds == null ? List.of() : locationIds, audience != null ? audience : PromotionAudience.EVERYONE,
            new DiscountTerms(target, kind, value, maxDiscount, minimumOrder),
            vendor ? Funding.vendor() : new Funding(funding != null ? funding : FundingParty.PLATFORM, platformShareBasisPoints),
            perCustomerLimit, totalUsageLimit, totalBudget, new OfferWindow(validFrom, validUntil), priority == null ? 0 : priority);
    }
}
