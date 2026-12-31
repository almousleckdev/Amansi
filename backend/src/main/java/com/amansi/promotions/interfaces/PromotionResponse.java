package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionScope;
import com.amansi.promotions.domain.PromotionView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PromotionResponse(
    UUID id,
    PromotionOwner owner,
    @Nullable UUID businessId,
    @Nullable String businessName,
    @Nullable UUID campaignId,
    String name,
    @Nullable String description,
    PromotionScope scope,
    List<UUID> locationIds,
    PromotionAudience audience,
    DiscountTarget target,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder,
    FundingParty funding,
    @Nullable Integer platformShareBasisPoints,
    @Nullable Integer perCustomerLimit,
    @Nullable Integer totalUsageLimit,
    @Nullable Long totalBudget,
    Instant validFrom,
    Instant validUntil,
    int priority,
    OfferStatus status,
    @Nullable String rejectionReason,
    boolean pausedByPlatform,
    long uses,
    long amountGiven,
    Instant createdAt) {

    static PromotionResponse from(PromotionView view) {
        return of(view.promotion(), view.businessName(), view.uses(), view.amountGiven());
    }

    static PromotionResponse from(Promotion promotion) {
        return of(promotion, null, 0, 0);
    }

    private static PromotionResponse of(Promotion promotion, @Nullable String businessName, long uses, long amountGiven) {
        var details = promotion.details();
        return new PromotionResponse(
            promotion.id(), promotion.owner(), promotion.businessId(), businessName, details.campaignId(), details.name(),
            details.description(), details.scope(), details.locationIds(), details.audience(), details.terms().target(),
            details.terms().kind(), details.terms().value(), details.terms().maxDiscount(), details.terms().minimumOrder(),
            details.funding().party(), details.funding().platformShareBasisPoints(), details.perCustomerLimit(),
            details.totalUsageLimit(), details.totalBudget(), details.window().from(), details.window().until(), details.priority(),
            promotion.status(), promotion.lifecycle().rejectionReason(), promotion.lifecycle().isPausedByPlatform(), uses, amountGiven, promotion.createdAt());
    }
}
