package com.amansi.promotions.interfaces;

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
    Instant validFrom,
    Instant validUntil,
    CampaignStatus status,
    boolean pausedByPlatform,
    long promotions,
    long coupons,
    long uses,
    long amountGiven,
    Instant createdAt) {

    static CampaignResponse from(CampaignView view) {
        return of(view.campaign(), view.businessName(), view.promotions(), view.coupons(), view.uses(), view.amountGiven());
    }

    static CampaignResponse from(Campaign campaign) {
        return of(campaign, null, 0, 0, 0, 0);
    }

    private static CampaignResponse of(
            Campaign campaign, @Nullable String businessName, long promotions, long coupons, long uses, long amountGiven) {
        return new CampaignResponse(
            campaign.id(), campaign.owner(), campaign.businessId(), businessName, campaign.name(), campaign.objective(),
            campaign.budget(), campaign.window().from(), campaign.window().until(), campaign.status(), campaign.isPausedByPlatform(), promotions, coupons, uses,
            amountGiven, campaign.createdAt());
    }
}
