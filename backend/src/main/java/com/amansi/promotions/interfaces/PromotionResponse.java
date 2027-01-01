package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.DiscountTarget;
import com.amansi.promotions.domain.FundingParty;
import com.amansi.promotions.domain.OfferStatus;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionAudience;
import com.amansi.promotions.domain.PromotionOccasion;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionResults;
import com.amansi.promotions.domain.PromotionScope;
import com.amansi.promotions.domain.PromotionView;
import com.amansi.promotions.domain.SelectionKind;
import org.jspecify.annotations.Nullable;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.List;
import java.util.Set;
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
    @Nullable String pauseReason,
    PromotionOccasion occasion,
    SelectionKind selection,
    List<UUID> itemIds,
    @Nullable Set<DayOfWeek> activeDays,
    @Nullable LocalTime activeFrom,
    @Nullable LocalTime activeUntil,
    @Nullable UUID feastId,
    long uses,
    long amountGiven,
    @Nullable Long sales,
    @Nullable Long newCustomers,
    Instant createdAt) {

    static PromotionResponse from(PromotionView view) {
        return of(view.promotion(), view.businessName(), view.results());
    }

    static PromotionResponse from(Promotion promotion) {
        return of(promotion, null, PromotionResults.NONE);
    }

    private static PromotionResponse of(Promotion promotion, @Nullable String businessName, PromotionResults results) {
        var details = promotion.details();
        var hours = details.hours();
        return new PromotionResponse(
            promotion.id(), promotion.owner(), promotion.businessId(), businessName, details.campaignId(), details.name(),
            details.description(), details.scope(), details.locationIds(), details.audience(), details.terms().target(),
            details.terms().kind(), details.terms().value(), details.terms().maxDiscount(), details.terms().minimumOrder(),
            details.funding().party(), details.funding().platformShareBasisPoints(), details.perCustomerLimit(),
            details.totalUsageLimit(), details.totalBudget(), details.window().from(), details.window().until(), details.priority(),
            promotion.status(), promotion.lifecycle().rejectionReason(), promotion.lifecycle().isPausedByPlatform(),
            promotion.lifecycle().pauseReason(), details.occasion(), details.selection().kind(), details.selection().itemIds(),
            hours == null ? null : hours.days(), hours == null ? null : hours.from(), hours == null ? null : hours.until(), details.feastId(),
            results.uses(), results.amountGiven(), results.sales(), results.newCustomers(), promotion.createdAt());
    }
}
