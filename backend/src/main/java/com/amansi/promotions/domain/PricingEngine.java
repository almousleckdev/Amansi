package com.amansi.promotions.domain;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.EnumMap;
import java.util.HashSet;
import java.util.List;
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
        var candidates = new ArrayList<Candidate>();
        bestPromotionPerTarget(context, promotions, promotionUsage).forEach((target, promotion) -> candidates.add(Candidate.of(promotion, usageOf(promotionUsage, promotion.id()))));
        var accepted = acceptedCoupon(context, couponsByCode, couponUsage, rejected);
        if (accepted.isPresent() && accepted.get().source() == CouponSource.REFERRAL && !candidates.isEmpty()) {
            accepted = referralOrPromotions(accepted.get(), candidates, context, rejected);
        }
        accepted.ifPresent(coupon -> candidates.add(Candidate.of(coupon)));
        candidates.sort(Comparator.comparingInt((Candidate candidate) -> candidate.terms().target().ordinal()).thenComparing(Candidate::isCoupon));

        var remaining = new EnumMap<DiscountTarget, Long>(DiscountTarget.class);
        for (var target : DiscountTarget.values()) {
            remaining.put(target, context.baseOf(target));
        }
        var allowance = Math.max(0, context.undiscountedTotal() - SMALLEST_PAYABLE);
        var applied = new ArrayList<AppliedDiscount>();
        var limits = new ArrayList<OfferLimit>();
        for (var candidate : candidates) {
            var target = candidate.terms().target();
            var amount = candidate.terms().amountOn(context.baseOf(target));
            amount = Math.min(amount, Math.min(remaining.get(target), allowance));
            amount = Math.min(amount, candidate.budgetLeft());
            if (amount <= 0) {
                if (candidate.isCoupon()) {
                    rejected.add(new RejectedCode(candidate.code(), CouponRejection.NO_EFFECT));
                }
                continue;
            }
            var split = candidate.funding().split(amount);
            applied.add(new AppliedDiscount(
                candidate.isCoupon() ? DiscountSource.COUPON : DiscountSource.PROMOTION, candidate.id(), candidate.label(), target,
                amount, split.platform(), split.vendor()));
            limits.add(candidate.limitFor(amount));
            remaining.merge(target, -amount, Long::sum);
            allowance -= amount;
        }
        var discount = applied.stream().mapToLong(AppliedDiscount::amount).sum();
        return new PricedOrder(applied, limits, rejected, context.undiscountedTotal() - discount);
    }

    private static Optional<Coupon> referralOrPromotions(
            Coupon referral, List<Candidate> promotionCandidates, PricingContext context, List<RejectedCode> rejected) {
        var promotionSaving = promotionCandidates.stream().mapToLong(candidate -> saving(candidate.terms(), context)).sum();
        if (saving(referral.terms(), context) > promotionSaving) {
            promotionCandidates.clear();
            return Optional.of(referral);
        }
        rejected.add(new RejectedCode(referral.code(), CouponRejection.CANNOT_COMBINE));
        return Optional.empty();
    }

    private static Map<DiscountTarget, Promotion> bestPromotionPerTarget(
            PricingContext context, List<Promotion> promotions, Map<UUID, OfferUsage> usage) {
        var best = new EnumMap<DiscountTarget, Promotion>(DiscountTarget.class);
        var order = Comparator
            .comparingLong((Promotion promotion) -> saving(promotion.terms(), context)).reversed()
            .thenComparing(Comparator.comparingInt(Promotion::priority).reversed())
            .thenComparing(Promotion::id);
        promotions.stream()
            .filter(promotion -> promotionEligible(promotion, context, usageOf(usage, promotion.id())))
            .sorted(order)
            .forEach(promotion -> best.putIfAbsent(promotion.terms().target(), promotion));
        return best;
    }

    private static boolean promotionEligible(Promotion promotion, PricingContext context, OfferUsage usage) {
        if (!promotion.lifecycle().isLive() || !promotion.window().contains(context.now())) {
            return false;
        }
        if (!promotion.appliesTo(context.businessId(), context.locationId())) {
            return false;
        }
        if (promotion.audience() == PromotionAudience.NEW_CUSTOMERS && !context.newCustomer()) {
            return false;
        }
        var minimum = promotion.terms().minimumOrder();
        if (minimum != null && context.foodSubtotal() < minimum) {
            return false;
        }
        var perCustomer = promotion.perCustomerLimit();
        if (perCustomer != null && usage.customerUses() >= perCustomer) {
            return false;
        }
        var total = promotion.totalUsageLimit();
        if (total != null && usage.totalUses() >= total) {
            return false;
        }
        var budget = promotion.totalBudget();
        return budget == null || usage.amountSpent() < budget;
    }

    private static Optional<Coupon> acceptedCoupon(
            PricingContext context, Map<String, Coupon> couponsByCode, Map<UUID, OfferUsage> usage, List<RejectedCode> rejected) {
        Coupon accepted = null;
        var seen = new HashSet<String>();
        for (var entered : context.couponCodes()) {
            var code = entered.trim().toUpperCase(java.util.Locale.ROOT);
            if (!seen.add(code)) {
                continue;
            }
            var coupon = couponsByCode.get(code);
            var problem = coupon == null ? CouponRejection.UNKNOWN_CODE : couponProblem(coupon, context, usageOf(usage, coupon.id()));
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

    private static CouponRejection couponProblem(Coupon coupon, PricingContext context, OfferUsage usage) {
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
        var minimum = coupon.terms().minimumOrder();
        if (minimum != null && context.foodSubtotal() < minimum) {
            return CouponRejection.MIN_ORDER_NOT_MET;
        }
        var perCustomer = coupon.usageLimitPerCustomer();
        var total = coupon.usageLimitTotal();
        if (perCustomer != null && usage.customerUses() >= perCustomer || total != null && usage.totalUses() >= total) {
            return CouponRejection.USAGE_LIMIT_REACHED;
        }
        return null;
    }

    private static long saving(DiscountTerms terms, PricingContext context) {
        return terms.amountOn(context.baseOf(terms.target()));
    }

    private static OfferUsage usageOf(Map<UUID, OfferUsage> usage, UUID id) {
        return usage.getOrDefault(id, OfferUsage.NONE);
    }
}
