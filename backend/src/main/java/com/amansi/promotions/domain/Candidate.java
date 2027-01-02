package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

record Candidate(
    UUID id, String label, String code, DiscountSource source, DiscountTarget target, long amount, Funding funding,
    @Nullable Long perCustomerLimit, @Nullable Long totalLimit, @Nullable Long budget) {

    static Candidate of(Promotion promotion, long amount) {
        return new Candidate(
            promotion.id(), promotion.name(), "", DiscountSource.PROMOTION, promotion.terms().target(), amount, promotion.funding(),
            asLong(promotion.perCustomerLimit()), asLong(promotion.totalUsageLimit()), promotion.totalBudget());
    }

    static Candidate of(Coupon coupon, long amount) {
        return new Candidate(
            coupon.id(), coupon.code(), coupon.code(), DiscountSource.COUPON, coupon.terms().target(), amount, coupon.funding(),
            asLong(coupon.usageLimitPerCustomer()), asLong(coupon.usageLimitTotal()), null);
    }

    static Candidate of(OfferedDish gift, long amount) {
        return new Candidate(
            gift.giftId(), gift.name(), "", DiscountSource.LOYALTY, DiscountTarget.FOOD, amount, Funding.vendor(), null,
            null, null);
    }

    boolean isCoupon() {
        return source == DiscountSource.COUPON;
    }

    OfferLimit limitFor(long given) {
        return new OfferLimit(source, id, perCustomerLimit, totalLimit, budget, given);
    }

    private static @Nullable Long asLong(@Nullable Integer value) {
        return value == null ? null : value.longValue();
    }
}
