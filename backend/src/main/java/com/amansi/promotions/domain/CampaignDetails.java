package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CampaignDetails(
    String name,
    @Nullable String objective,
    @Nullable Long budget,
    OfferWindow window,
    @Nullable String headline,
    @Nullable UUID feastId,
    @Nullable GiftTerms coupon) {

    private static final int MAX_NAME = 120;
    private static final int MAX_OBJECTIVE = 500;
    private static final int MAX_HEADLINE = 60;

    public CampaignDetails {
        name = name.trim();
        if (name.isEmpty() || name.length() > MAX_NAME) {
            throw new IllegalArgumentException("the name must be 1 to 120 characters");
        }
        if (objective != null && objective.length() > MAX_OBJECTIVE) {
            throw new IllegalArgumentException("the objective must be at most 500 characters");
        }
        if (budget != null && budget <= 0) {
            throw new IllegalArgumentException("the budget must be positive");
        }
        if (headline != null && (headline.isBlank() || headline.length() > MAX_HEADLINE)) {
            throw new IllegalArgumentException("the title customers see must be 1 to 60 characters");
        }
        if (coupon != null && budget != null && budget < coupon.amount()) {
            throw new IllegalArgumentException("the budget must cover at least one coupon");
        }
        if (headline != null && feastId == null) {
            throw new IllegalArgumentException("a banner names the feast whose restaurants it shows");
        }
    }

    public boolean givesCoupon() {
        return coupon != null;
    }

    public boolean hasBanner() {
        return headline != null;
    }
}
