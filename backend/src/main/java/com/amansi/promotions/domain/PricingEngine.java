package com.amansi.promotions.domain;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public final class PricingEngine {

    private static final long SMALLEST_PAYABLE = 1;

    private PricingEngine() {
    }

    public static PricedOrder price(
            PricingContext context, List<Promotion> promotions, Map<UUID, OfferUsage> promotionUsage,
            Map<String, Coupon> couponsByCode, Map<UUID, OfferUsage> couponUsage) {
        var rejected = new ArrayList<RejectedCode>();
        var eligible = promotions.stream()
            .filter(promotion -> OfferEligibility.allows(promotion, context, usageOf(promotionUsage, promotion.id())))
            .toList();
        var dishDeals = DishDeals.best(context, eligible, promotionUsage);
        var candidates = promotionsToApply(context, eligible, promotionUsage, dishDeals);
        var coupon = acceptedCoupon(context, couponsByCode, couponUsage, rejected)
            .map(accepted -> Candidate.of(accepted, accepted.terms().amountOn(context.baseOf(accepted.terms().target()))));
        if (coupon.isPresent() && isReferral(coupon.get(), couponsByCode) && !candidates.isEmpty()) {
            coupon = referralOrPromotions(coupon.get(), candidates, rejected);
        }
        coupon.ifPresent(candidates::add);
        candidates.sort(Comparator.comparingInt((Candidate candidate) -> candidate.target().ordinal()).thenComparing(Candidate::isCoupon));
        return apply(context, candidates, dishDeals, rejected);
    }

    private static PricedOrder apply(
            PricingContext context, List<Candidate> candidates, DishDeals dishDeals, List<RejectedCode> rejected) {
        var remaining = new EnumMap<DiscountTarget, Long>(DiscountTarget.class);
        for (var target : DiscountTarget.values()) {
            remaining.put(target, context.baseOf(target));
        }
        var allowance = Math.max(0, context.undiscountedTotal() - SMALLEST_PAYABLE);
        var restaurantLeft = RestaurantDiscountLimit.of(context.foodSubtotal());
        var applied = new ArrayList<AppliedDiscount>();
        var limits = new ArrayList<OfferLimit>();
        for (var candidate : candidates) {
            var amount = Math.min(candidate.amount(), Math.min(remaining.get(candidate.target()), allowance));
            if (candidate.funding().chargesRestaurant()) {
                amount = Math.min(amount, restaurantLeft);
            }
            if (amount <= 0) {
                if (candidate.isCoupon()) {
                    rejected.add(new RejectedCode(candidate.code(), CouponRejection.NO_EFFECT));
                }
                continue;
            }
            var split = candidate.funding().split(amount);
            applied.add(new AppliedDiscount(
                candidate.source(), candidate.id(), candidate.label(), candidate.target(), amount, split.platform(), split.vendor()));
            limits.add(candidate.limitFor(amount));
            remaining.merge(candidate.target(), -amount, Long::sum);
            allowance -= amount;
            restaurantLeft -= split.vendor();
        }
        var discount = applied.stream().mapToLong(AppliedDiscount::amount).sum();
        return new PricedOrder(applied, dishDeals.linesOf(applied), limits, rejected, context.undiscountedTotal() - discount);
    }

    private static List<Candidate> promotionsToApply(
            PricingContext context, List<Promotion> eligible, Map<UUID, OfferUsage> usage, DishDeals dishDeals) {
        var wholeOrder = bestWholeOrderPerTarget(context, eligible, usage);
        var onFood = wholeOrder.get(DiscountTarget.FOOD);
        if (dishDeals.total() <= (onFood == null ? 0 : onFood.amount())) {
            return new ArrayList<>(wholeOrder.values());
        }
        wholeOrder.remove(DiscountTarget.FOOD);
        var candidates = new ArrayList<>(dishDeals.candidates());
        candidates.addAll(wholeOrder.values());
        return candidates;
    }

    private static Map<DiscountTarget, Candidate> bestWholeOrderPerTarget(
            PricingContext context, List<Promotion> eligible, Map<UUID, OfferUsage> usage) {
        var best = new EnumMap<DiscountTarget, Candidate>(DiscountTarget.class);
        eligible.stream()
            .filter(promotion -> promotion.selection().isWholeMenu())
            .sorted(Comparator
                .comparingLong((Promotion promotion) -> saving(promotion, context, usage)).reversed()
                .thenComparing(Comparator.comparingInt(Promotion::priority).reversed())
                .thenComparing(Promotion::id))
            .forEach(promotion -> best.putIfAbsent(
                promotion.terms().target(), Candidate.of(promotion, saving(promotion, context, usage))));
        return best;
    }

    private static long saving(Promotion promotion, PricingContext context, Map<UUID, OfferUsage> usage) {
        var amount = Math.min(
            promotion.terms().amountOn(context.baseOf(promotion.terms().target())),
            promotion.budgetLeft(usageOf(usage, promotion.id())));
        return promotion.funding().chargesRestaurant()
            ? Math.min(amount, RestaurantDiscountLimit.of(context.foodSubtotal())) : amount;
    }

    private static boolean isReferral(Candidate coupon, Map<String, Coupon> couponsByCode) {
        return couponsByCode.get(coupon.code()).source() == CouponSource.REFERRAL;
    }

    private static Optional<Candidate> referralOrPromotions(
            Candidate referral, List<Candidate> promotions, List<RejectedCode> rejected) {
        if (referral.amount() > promotions.stream().mapToLong(Candidate::amount).sum()) {
            promotions.clear();
            return Optional.of(referral);
        }
        rejected.add(new RejectedCode(referral.code(), CouponRejection.CANNOT_COMBINE));
        return Optional.empty();
    }

    private static Optional<Coupon> acceptedCoupon(
            PricingContext context, Map<String, Coupon> couponsByCode, Map<UUID, OfferUsage> usage, List<RejectedCode> rejected) {
        Coupon accepted = null;
        var seen = new HashSet<String>();
        for (var entered : context.couponCodes()) {
            var code = entered.trim().toUpperCase(Locale.ROOT);
            if (!seen.add(code)) {
                continue;
            }
            var coupon = couponsByCode.get(code);
            var problem = coupon == null
                ? CouponRejection.UNKNOWN_CODE : OfferEligibility.problemWith(coupon, context, usageOf(usage, coupon.id()));
            if (problem == null && accepted != null) {
                problem = CouponRejection.CANNOT_COMBINE;
            }
            if (problem != null) {
                rejected.add(new RejectedCode(code, problem));
            } else {
                accepted = coupon;
            }
        }
        return Optional.ofNullable(accepted);
    }

    private static OfferUsage usageOf(Map<UUID, OfferUsage> usage, UUID id) {
        return usage.getOrDefault(id, OfferUsage.NONE);
    }
}
