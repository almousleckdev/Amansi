package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record CampaignView(
    Campaign campaign, @Nullable String businessName, long promotions, long coupons, long uses, long amountGiven) {
}
