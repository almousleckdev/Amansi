package com.amansi.promotions.interfaces;

import com.amansi.promotions.domain.GiftTerms;
import com.amansi.promotions.domain.Campaign;
import com.amansi.promotions.domain.CampaignStatus;
import com.amansi.promotions.domain.CampaignView;
import com.amansi.promotions.domain.PromotionOwner;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record CampaignResponse(
    UUID id,
    PromotionOwner owner,
    @Nullable UUID businessId,
    @Nullable String businessName,
    String name,
    @Nullable String objective,
    @Nullable Long budget,
    @Nullable String headline,
    @Nullable UUID feastId,
    @Nullable String feastName,
    @Nullable GiftTerms coupon,
    Instant validFrom,
    Instant validUntil,
    CampaignStatus status,
    boolean pausedByPlatform,
    long promotions,
    long coupons,
    long couponsGiven,
    long uses,
    long amountGiven,
    Instant createdAt) {

    static CampaignResponse from(CampaignView view) {
        return of(view.campaign(), view.businessName(), view.feastName(), view.promotions(), view.coupons(), view.couponsGiven(), view.uses(), view.amountGiven());
    }

    static CampaignResponse from(Campaign campaign) {
        return of(campaign, null, null, 0, 0, 0, 0, 0);
    }

    private static CampaignResponse of(
            Campaign campaign, @Nullable String businessName, @Nullable String feastName, long promotions, long coupons, long couponsGiven,
            long uses, long amountGiven) {
        var details = campaign.details();
        return new CampaignResponse(
            campaign.id(), campaign.owner(), campaign.businessId(), businessName, details.name(), details.objective(),
            details.budget(), details.headline(), details.feastId(), feastName, details.coupon(),
            details.window().from(), details.window().until(), campaign.status(), campaign.isPausedByPlatform(), promotions, coupons, couponsGiven,
            uses, amountGiven, campaign.createdAt());
    }
}
