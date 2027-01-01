package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record CampaignView(
    Campaign campaign, @Nullable String businessName, @Nullable String feastName, long promotions, long coupons, long couponsGiven,
    long uses, long amountGiven) {
}
