package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CouponDetails(
    String code,
    @Nullable UUID campaignId,
    @Nullable String description,
    DiscountTerms terms,
    Funding funding,
    OfferWindow window,
    @Nullable Integer usageLimitTotal,
    @Nullable Integer usageLimitPerCustomer,
    boolean listed) {

    public CouponDetails(
            String code, @Nullable UUID campaignId, @Nullable String description, DiscountTerms terms, Funding funding,
            OfferWindow window, @Nullable Integer usageLimitTotal, @Nullable Integer usageLimitPerCustomer) {
        this(code, campaignId, description, terms, funding, window, usageLimitTotal, usageLimitPerCustomer, true);
    }

    public CouponDetails {
        if (description != null && description.length() > 500) {
            throw new IllegalArgumentException("the description must be at most 500 characters");
        }
        if (terms.isBundle()) {
            throw new IllegalArgumentException("a coupon takes a percentage or an amount off");
        }
        if (usageLimitTotal != null && usageLimitTotal <= 0 || usageLimitPerCustomer != null && usageLimitPerCustomer <= 0) {
            throw new IllegalArgumentException("a limit must be positive");
        }
    }
}
