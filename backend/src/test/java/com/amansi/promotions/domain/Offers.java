package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Set;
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

    static DiscountTerms oneFree() {
        return new DiscountTerms(DiscountTarget.FOOD, DiscountKind.ONE_FREE, 1, null, null);
    }

    static DiscountTerms setPrice(long price) {
        return new DiscountTerms(DiscountTarget.FOOD, DiscountKind.SET_PRICE, price, null, null);
    }

    static PromotionDetails details(DiscountTerms terms, Funding funding, PromotionScope scope, List<UUID> locations) {
        return new PromotionDetails(null, "Offer", null, scope, locations, PromotionAudience.EVERYONE, terms, funding, null, null, null, OPEN, 0,
            PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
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
        promotion.submit(NOW);
        return promotion;
    }

    static Promotion with(PromotionDetails details, PromotionOwner owner) {
        var promotion = Promotion.create(owner, owner == PromotionOwner.VENDOR ? BUSINESS : null, ADMIN, details, NOW);
        if (owner == PromotionOwner.VENDOR) {
            promotion.submit(NOW);
        } else {
            promotion.activate(ADMIN, NOW);
        }
        return promotion;
    }

    static Promotion consentedPromotion(PromotionDetails details) {
        return Promotion.restore(
            UUID.randomUUID(), PromotionOwner.PLATFORM, null, ADMIN, NOW, OfferLifecycle.restore(OfferStatus.ACTIVE, ADMIN, NOW, null, false, null), details, NOW);
    }

    static Coupon consentedCoupon(CouponDetails details) {
        return Coupon.restore(
            UUID.randomUUID(), CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, NOW, OfferLifecycle.restore(OfferStatus.ACTIVE, ADMIN, NOW, null, false, null), details, NOW);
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
        coupon.submit(NOW);
        return coupon;
    }

    static Coupon withDetails(CouponDetails details) {
        var coupon = Coupon.create(CouponSource.MANUAL, PromotionOwner.PLATFORM, null, ADMIN, details, NOW);
        coupon.activate(ADMIN, NOW);
        return coupon;
    }

    static PricingContext order(long food, long delivery, long commission, String... codes) {
        return orderOf(List.of(dish(food)), delivery, commission, codes);
    }

    static PricingContext orderOf(List<OrderedDish> dishes, long delivery, long commission, String... codes) {
        return orderAt(NOW, dishes, delivery, commission, codes);
    }

    static PricingContext orderAt(Instant moment, List<OrderedDish> dishes, long delivery, long commission, String... codes) {
        return new PricingContext(
            UUID.randomUUID(), false, BUSINESS, LOCATION, dishes, delivery, commission, List.of(codes), moment, ZoneOffset.UTC);
    }

    static OrderedDish dish(long price) {
        return new OrderedDish(UUID.randomUUID(), Set.of(), 1, price);
    }

    static Promotion dishPromotion(DiscountTerms terms, UUID... dishes) {
        return with(dishDetails(terms, PromotionSelection.dishes(List.of(dishes)), null), PromotionOwner.VENDOR);
    }

    static PromotionDetails dishDetails(DiscountTerms terms, PromotionSelection selection, @Nullable Long budget) {
        return new PromotionDetails(
            null, "Offer", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), null, null,
            budget, OPEN, 0, PromotionOccasion.OTHER, selection, null, null);
    }
}
