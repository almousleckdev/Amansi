package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

final class Offers {

    static final Instant NOW = Instant.parse("2026-10-10T12:00:00Z");
    static final UUID ADMIN = UUID.randomUUID();
    static final UUID BUSINESS = UUID.randomUUID();
    static final UUID LOCATION = UUID.randomUUID();
    static final OfferWindow OPEN = new OfferWindow(NOW.minusSeconds(3600), NOW.plusSeconds(3600));

    private Offers() {
    }

    static DiscountTerms fixed(DiscountTarget target, long amount) {
        return new DiscountTerms(target, DiscountKind.FIXED, amount, null, null);
    }

    static DiscountTerms percent(DiscountTarget target, long basisPoints) {
        return new DiscountTerms(target, DiscountKind.PERCENTAGE, basisPoints, null, null);
    }

    static PromotionDetails details(DiscountTerms terms, Funding funding, PromotionScope scope, List<UUID> locations) {
        return new PromotionDetails(null, "Offer", null, scope, locations, PromotionAudience.EVERYONE, terms, funding, null, null, null, OPEN, 0);
    }

    static Promotion platformPromotion(DiscountTerms terms) {
        var promotion = Promotion.create(
            PromotionOwner.PLATFORM, null, ADMIN, details(terms, Funding.platform(), PromotionScope.PLATFORM_WIDE, List.of()), NOW);
        promotion.activate(ADMIN, NOW);
        return promotion;
    }

    static Promotion vendorPromotion(DiscountTerms terms) {
        var promotion = Promotion.create(
            PromotionOwner.VENDOR, BUSINESS, ADMIN, details(terms, Funding.vendor(), PromotionScope.BUSINESS, List.of()), NOW);
        promotion.submit(new ApprovalPolicy(10_000, 1_000_000, false), NOW);
        return promotion;
    }

    static Promotion with(PromotionDetails details, PromotionOwner owner) {
        var promotion = Promotion.create(owner, owner == PromotionOwner.VENDOR ? BUSINESS : null, ADMIN, details, NOW);
        if (owner == PromotionOwner.VENDOR) {
            promotion.submit(new ApprovalPolicy(10_000, 1_000_000, false), NOW);
        } else {
            promotion.activate(ADMIN, NOW);
        }
        return promotion;
    }

    static Promotion consentedPromotion(PromotionDetails details) {
        return Promotion.restore(
            UUID.randomUUID(), PromotionOwner.PLATFORM, null, ADMIN, NOW, OfferLifecycle.restore(OfferStatus.ACTIVE, ADMIN, NOW, null, false), details, NOW);
    }

    static Coupon consentedCoupon(CouponDetails details) {
        return Coupon.restore(
            UUID.randomUUID(), CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, NOW, OfferLifecycle.restore(OfferStatus.ACTIVE, ADMIN, NOW, null, false), details, NOW);
    }

    static CouponDetails couponDetails(String code, DiscountTerms terms, Funding funding) {
        return new CouponDetails(code, null, null, terms, funding, OPEN, null, null);
    }

    static Coupon platformCoupon(String code, DiscountTerms terms) {
        var coupon = Coupon.create(CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, couponDetails(code, terms, Funding.platform()), NOW);
        coupon.activate(ADMIN, NOW);
        return coupon;
    }

    static Coupon vendorCoupon(String code, DiscountTerms terms) {
        var coupon = Coupon.create(CouponSource.MANUAL, PromotionOwner.VENDOR, BUSINESS, ADMIN, couponDetails(code, terms, Funding.vendor()), NOW);
        coupon.submit(new ApprovalPolicy(10_000, 1_000_000, false), NOW);
        return coupon;
    }

    static Coupon withDetails(CouponDetails details) {
        var coupon = Coupon.create(CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, details, NOW);
        coupon.activate(ADMIN, NOW);
        return coupon;
    }

    static PricingContext order(long food, long delivery, long commission, String... codes) {
        return new PricingContext(UUID.randomUUID(), false, BUSINESS, LOCATION, food, delivery, commission, List.of(codes), NOW);
    }
}
