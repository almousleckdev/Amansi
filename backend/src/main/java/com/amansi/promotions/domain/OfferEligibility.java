package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

final class OfferEligibility {

    private OfferEligibility() {
    }

    static boolean allows(Promotion promotion, PricingContext context, OfferUsage usage) {
        if (!promotion.lifecycle().isLive() || !promotion.runsAt(context.now(), context.zone())) {
            return false;
        }
        if (!promotion.appliesTo(context.businessId(), context.locationId())) {
            return false;
        }
        if (promotion.audience() == PromotionAudience.NEW_CUSTOMERS && !context.newCustomer()) {
            return false;
        }
        return reachesMinimum(promotion.terms(), context) && promotion.hasUsesLeft(usage);
    }

    static @Nullable CouponRejection problemWith(Coupon coupon, PricingContext context, OfferUsage usage) {
        if (!coupon.lifecycle().isLive()) {
            return CouponRejection.NOT_ACTIVE;
        }
        if (context.now().isBefore(coupon.window().from())) {
            return CouponRejection.NOT_YET_VALID;
        }
        if (!coupon.window().contains(context.now())) {
            return CouponRejection.EXPIRED;
        }
        if (!coupon.isHeldBy(context.customerId())) {
            return CouponRejection.UNKNOWN_CODE;
        }
        if (coupon.owner() == PromotionOwner.VENDOR && !context.businessId().equals(coupon.businessId())) {
            return CouponRejection.NOT_FOR_THIS_RESTAURANT;
        }
        if (!reachesMinimum(coupon.terms(), context)) {
            return CouponRejection.MIN_ORDER_NOT_MET;
        }
        return usage.allowsAnother(coupon.usageLimitPerCustomer(), coupon.usageLimitTotal()) ? null : CouponRejection.USAGE_LIMIT_REACHED;
    }

    private static boolean reachesMinimum(DiscountTerms terms, PricingContext context) {
        return terms.minimumOrder() == null || context.foodSubtotal() >= terms.minimumOrder();
    }
}
