package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

record Candidate(
    UUID id, String label, String code, boolean isCoupon, DiscountTarget target, long amount, Funding funding,
    @Nullable Long perCustomerLimit, @Nullable Long totalLimit, @Nullable Long budget) {

    static Candidate of(Promotion promotion, long amount) {
        return new Candidate(
            promotion.id(), promotion.name(), "", false, promotion.terms().target(), amount, promotion.funding(),
            asLong(promotion.perCustomerLimit()), asLong(promotion.totalUsageLimit()), promotion.totalBudget());
    }

    static Candidate of(Coupon coupon, long amount) {
        return new Candidate(
            coupon.id(), coupon.code(), coupon.code(), true, coupon.terms().target(), amount, coupon.funding(),
            asLong(coupon.usageLimitPerCustomer()), asLong(coupon.usageLimitTotal()), null);
    }

    DiscountSource source() {
        return isCoupon ? DiscountSource.COUPON : DiscountSource.PROMOTION;
    }

    OfferLimit limitFor(long given) {
        return new OfferLimit(source(), id, perCustomerLimit, totalLimit, budget, given);
    }

    private static @Nullable Long asLong(@Nullable Integer value) {
        return value == null ? null : value.longValue();
    }
}
