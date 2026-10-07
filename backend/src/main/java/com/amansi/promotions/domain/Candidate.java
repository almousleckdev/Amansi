package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

record Candidate(
    UUID id, String label, String code, boolean isCoupon, DiscountTerms terms, Funding funding, long budgetLeft,
    @Nullable Long perCustomerLimit, @Nullable Long totalLimit, @Nullable Long budget) {

    static Candidate of(Promotion promotion, OfferUsage usage) {
        var budget = promotion.totalBudget();
        return new Candidate(
            promotion.id(), promotion.name(), "", false, promotion.terms(), promotion.funding(),
            budget == null ? Long.MAX_VALUE : Math.max(0, budget - usage.amountSpent()),
            asLong(promotion.perCustomerLimit()), asLong(promotion.totalUsageLimit()), budget);
    }

    static Candidate of(Coupon coupon) {
        return new Candidate(
            coupon.id(), coupon.code(), coupon.code(), true, coupon.terms(), coupon.funding(), Long.MAX_VALUE,
            asLong(coupon.usageLimitPerCustomer()), asLong(coupon.usageLimitTotal()), null);
    }

    OfferLimit limitFor(long amount) {
        return new OfferLimit(
            isCoupon ? DiscountSource.COUPON : DiscountSource.PROMOTION, id, perCustomerLimit, totalLimit, budget, amount);
    }

    private static @Nullable Long asLong(@Nullable Integer value) {
        return value == null ? null : value.longValue();
    }
}
