package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.UUID;

import static com.amansi.promotions.domain.Offers.BUSINESS;
import static com.amansi.promotions.domain.Offers.LOCATION;
import static com.amansi.promotions.domain.Offers.NOW;
import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.order;
import static com.amansi.promotions.domain.Offers.percent;
import static org.assertj.core.api.Assertions.assertThat;

class PricingEngineTests {

    private static final Map<UUID, OfferUsage> NO_USAGE = Map.of();

    private static PricedOrder price(PricingContext context, List<Promotion> promotions, Coupon... coupons) {
        var byCode = new java.util.HashMap<String, Coupon>();
        for (var coupon : coupons) {
            byCode.put(coupon.code(), coupon);
        }
        return PricingEngine.price(context, promotions, NO_USAGE, byCode, NO_USAGE);
    }

    @Test
    void withoutAnyOfferTheCustomerPaysEverything() {
        var priced = price(order(10_000, 1_140, 1_500), List.of());

        assertThat(priced.discounts()).isEmpty();
        assertThat(priced.total()).isEqualTo(12_640);
    }

    @Test
    void aPlatformCouponOnTheFoodIsAbsorbedByAmansi() {
        var coupon = Offers.platformCoupon("AMANSI1000", fixed(DiscountTarget.FOOD, 1_000));

        var priced = price(order(10_000, 1_140, 1_500, "amansi1000"), List.of(), coupon);

        assertThat(priced.total()).isEqualTo(11_640);
        assertThat(priced.platformFunded()).isEqualTo(1_000);
        assertThat(priced.vendorFunded()).isZero();
        assertThat(priced.discounts()).singleElement().satisfies(discount -> assertThat(discount.source()).isEqualTo(DiscountSource.COUPON));
    }

    @Test
    void aRestaurantPromotionIsPaidByTheRestaurant() {
        var priced = price(order(10_000, 1_140, 1_500), List.of(Offers.vendorPromotion(fixed(DiscountTarget.FOOD, 1_000))));

        assertThat(priced.total()).isEqualTo(11_640);
        assertThat(priced.vendorFunded()).isEqualTo(1_000);
        assertThat(priced.platformFunded()).isZero();
    }

    @Test
    void aSplitAddsUpToTheDiscountWithNoRoundingLeak() {
        var details = Offers.details(fixed(DiscountTarget.FOOD, 1_001), new Funding(FundingParty.SPLIT, 6_000), PromotionScope.PLATFORM_WIDE, List.of());
        var promotion = Offers.consentedPromotion(details);

        var split = promotion.funding().split(1_001);

        assertThat(split.platform()).isEqualTo(601);
        assertThat(split.vendor()).isEqualTo(400);
        assertThat(split.total()).isEqualTo(1_001);
    }

    @Test
    void aPercentageIsRoundedHalfUpOnce() {
        var priced = price(order(10_005, 0, 0), List.of(Offers.vendorPromotion(percent(DiscountTarget.FOOD, 2_000))));

        assertThat(priced.totalDiscount()).isEqualTo(2_001);
        assertThat(priced.total()).isEqualTo(8_004);
    }

    @Test
    void aPercentageCanBeCapped() {
        var capped = new DiscountTerms(DiscountTarget.FOOD, DiscountKind.PERCENTAGE, 5_000, 1_500L, null);

        var priced = price(order(10_000, 0, 0), List.of(Offers.vendorPromotion(capped)));

        assertThat(priced.totalDiscount()).isEqualTo(1_500);
    }

    @Test
    void aFixedDiscountLargerThanTheFoodIsCappedNotRejected() {
        var priced = price(order(10_000, 1_140, 1_500), List.of(Offers.platformPromotion(fixed(DiscountTarget.FOOD, 20_000))));

        assertThat(priced.discountOn(DiscountTarget.FOOD)).isEqualTo(10_000);
        assertThat(priced.total()).isEqualTo(2_640);
    }

    @Test
    void freeDeliveryLeavesTheFoodAndTheCommissionUntouched() {
        var priced = price(order(10_000, 1_140, 1_500), List.of(Offers.platformPromotion(percent(DiscountTarget.DELIVERY_FEE, 10_000))));

        assertThat(priced.discountOn(DiscountTarget.DELIVERY_FEE)).isEqualTo(1_140);
        assertThat(priced.discountOn(DiscountTarget.FOOD)).isZero();
        assertThat(priced.total()).isEqualTo(11_500);
        assertThat(priced.platformFunded()).isEqualTo(1_140);
    }

    @Test
    void anOrderIsNeverFreeSoTheCardProviderCanCharge() {
        var promotions = List.of(
            Offers.platformPromotion(percent(DiscountTarget.FOOD, 10_000)),
            Offers.platformPromotion(percent(DiscountTarget.DELIVERY_FEE, 10_000)),
            Offers.platformPromotion(percent(DiscountTarget.SERVICE_FEE, 10_000)));

        var priced = price(order(10_000, 1_140, 1_500), promotions);

        assertThat(priced.total()).isEqualTo(1);
        assertThat(priced.totalDiscount()).isEqualTo(12_639);
    }

    @Test
    void onlyTheBestPromotionOfATargetApplies() {
        var small = Offers.vendorPromotion(fixed(DiscountTarget.FOOD, 500));
        var large = Offers.vendorPromotion(fixed(DiscountTarget.FOOD, 1_500));

        var priced = price(order(10_000, 0, 0), List.of(small, large));

        assertThat(priced.discounts()).singleElement().satisfies(discount -> assertThat(discount.sourceId()).isEqualTo(large.id()));
    }

    @Test
    void aTieIsBrokenByPriorityThenByIdSoTheResultNeverChanges() {
        var lowDetails = new PromotionDetails(null, "Low", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.EVERYONE, fixed(DiscountTarget.FOOD, 500), Funding.platform(), null, null, null, Offers.OPEN, 1, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var highDetails = new PromotionDetails(null, "High", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.EVERYONE, fixed(DiscountTarget.FOOD, 500), Funding.platform(), null, null, null, Offers.OPEN, 9, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var low = Offers.with(lowDetails, PromotionOwner.PLATFORM);
        var high = Offers.with(highDetails, PromotionOwner.PLATFORM);

        var one = price(order(10_000, 0, 0), List.of(low, high));
        var other = price(order(10_000, 0, 0), List.of(high, low));

        assertThat(one.discounts().get(0).label()).isEqualTo("High");
        assertThat(other).isEqualTo(one);
    }

    @Test
    void aPromotionAndACouponCombineAndAreAppliedInOrder() {
        var promotion = Offers.vendorPromotion(percent(DiscountTarget.FOOD, 1_000));
        var coupon = Offers.platformCoupon("WELCOME5", fixed(DiscountTarget.FOOD, 500));

        var priced = price(order(10_000, 0, 0, "WELCOME5"), List.of(promotion), coupon);

        assertThat(priced.discounts()).extracting(AppliedDiscount::source).containsExactly(DiscountSource.PROMOTION, DiscountSource.COUPON);
        assertThat(priced.total()).isEqualTo(8_500);
    }

    @Test
    void aSecondCouponIsRefusedAsCannotCombine() {
        var first = Offers.platformCoupon("FIRST100", fixed(DiscountTarget.FOOD, 100));
        var second = Offers.platformCoupon("SECOND200", fixed(DiscountTarget.FOOD, 200));

        var priced = price(order(10_000, 0, 0, "FIRST100", "SECOND200"), List.of(), first, second);

        assertThat(priced.discounts()).singleElement().satisfies(discount -> assertThat(discount.sourceId()).isEqualTo(first.id()));
        assertThat(priced.rejectedCodes()).containsExactly(new RejectedCode("SECOND200", CouponRejection.CANNOT_COMBINE));
    }

    @Test
    void theSameCodeEnteredTwiceCountsOnce() {
        var coupon = Offers.platformCoupon("ONCE100", fixed(DiscountTarget.FOOD, 100));

        var priced = price(order(10_000, 0, 0, "ONCE100", "once100"), List.of(), coupon);

        assertThat(priced.discounts()).hasSize(1);
        assertThat(priced.rejectedCodes()).isEmpty();
    }

    @Test
    void aCouponIsRefusedWithThePreciseReason() {
        var paused = Offers.platformCoupon("PAUSED10", fixed(DiscountTarget.FOOD, 100));
        paused.pause(PromotionOwner.PLATFORM, "Checked by Naddina", NOW);
        var future = Offers.withDetails(new CouponDetails("FUTURE10", null, null, fixed(DiscountTarget.FOOD, 100), Funding.platform(),
            new OfferWindow(NOW.plusSeconds(60), NOW.plus(Duration.ofDays(1))), null, null));
        var expired = Offers.withDetails(new CouponDetails("OLDCODE10", null, null, fixed(DiscountTarget.FOOD, 100), Funding.platform(),
            new OfferWindow(NOW.minus(Duration.ofDays(2)), NOW.minusSeconds(60)), null, null));
        var minimum = Offers.withDetails(new CouponDetails("BIGORDER", null, null,
            new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, 100, null, 20_000L), Funding.platform(), Offers.OPEN, null, null));
        var other = Offers.vendorCoupon("OTHERSHOP", fixed(DiscountTarget.FOOD, 100));
        var elsewhere = new PricingContext(UUID.randomUUID(), false, UUID.randomUUID(), LOCATION, List.of(Offers.dish(10_000)), 0, 0,
            List.of("PAUSED10", "FUTURE10", "OLDCODE10", "BIGORDER", "OTHERSHOP", "NOSUCHCODE"), NOW, ZoneOffset.UTC);

        var priced = price(elsewhere, List.of(), paused, future, expired, minimum, other);

        assertThat(priced.discounts()).isEmpty();
        assertThat(priced.rejectedCodes()).containsExactly(
            new RejectedCode("PAUSED10", CouponRejection.NOT_ACTIVE),
            new RejectedCode("FUTURE10", CouponRejection.NOT_YET_VALID),
            new RejectedCode("OLDCODE10", CouponRejection.EXPIRED),
            new RejectedCode("BIGORDER", CouponRejection.MIN_ORDER_NOT_MET),
            new RejectedCode("OTHERSHOP", CouponRejection.NOT_FOR_THIS_RESTAURANT),
            new RejectedCode("NOSUCHCODE", CouponRejection.UNKNOWN_CODE));
        assertThat(BUSINESS).isNotEqualTo(elsewhere.businessId());
    }

    @Test
    void aCouponThatChangesNothingIsReportedNotSilentlyApplied() {
        var freeDelivery = Offers.platformCoupon("FREESHIP", percent(DiscountTarget.DELIVERY_FEE, 10_000));

        var priced = price(order(10_000, 0, 1_500, "FREESHIP"), List.of(), freeDelivery);

        assertThat(priced.rejectedCodes()).containsExactly(new RejectedCode("FREESHIP", CouponRejection.NO_EFFECT));
    }

    @Test
    void couponLimitsCountedFromUsage() {
        var details = new CouponDetails("LIMITED5", null, null, fixed(DiscountTarget.FOOD, 100), Funding.platform(), Offers.OPEN, 10, 1);
        var coupon = Offers.withDetails(details);
        var context = order(10_000, 0, 0, "LIMITED5");

        var usedByMe = PricingEngine.price(context, List.of(), NO_USAGE, Map.of("LIMITED5", coupon), Map.of(coupon.id(), new OfferUsage(3, 1, 300)));
        var soldOut = PricingEngine.price(context, List.of(), NO_USAGE, Map.of("LIMITED5", coupon), Map.of(coupon.id(), new OfferUsage(10, 0, 1_000)));
        var fine = PricingEngine.price(context, List.of(), NO_USAGE, Map.of("LIMITED5", coupon), Map.of(coupon.id(), new OfferUsage(9, 0, 900)));

        assertThat(usedByMe.rejectedCodes()).containsExactly(new RejectedCode("LIMITED5", CouponRejection.USAGE_LIMIT_REACHED));
        assertThat(soldOut.rejectedCodes()).containsExactly(new RejectedCode("LIMITED5", CouponRejection.USAGE_LIMIT_REACHED));
        assertThat(fine.discounts()).hasSize(1);
    }

    @Test
    void aPromotionOnlyAppliesInsideItsWindowScopeAudienceAndMinimum() {
        var firstOrder = new PromotionDetails(null, "First", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.NEW_CUSTOMERS, fixed(DiscountTarget.FOOD, 500), Funding.platform(), null, null, null, Offers.OPEN, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var atTwoLocations = new PromotionDetails(null, "Elsewhere", null, PromotionScope.LOCATIONS, List.of(UUID.randomUUID()), PromotionAudience.EVERYONE, fixed(DiscountTarget.FOOD, 500), Funding.vendor(), null, null, null, Offers.OPEN, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var minimum = new PromotionDetails(null, "Big", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.EVERYONE, new DiscountTerms(DiscountTarget.FOOD, DiscountKind.FIXED, 500, null, 50_000L), Funding.platform(), null, null, null, Offers.OPEN, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var promotions = List.of(
            Offers.with(firstOrder, PromotionOwner.PLATFORM),
            Offers.with(atTwoLocations, PromotionOwner.VENDOR),
            Offers.with(minimum, PromotionOwner.PLATFORM));

        var regular = price(order(10_000, 0, 0), promotions);
        var newcomer = PricingEngine.price(
            new PricingContext(UUID.randomUUID(), true, BUSINESS, LOCATION, List.of(Offers.dish(10_000)), 0, 0, List.of(), NOW, ZoneOffset.UTC), promotions, NO_USAGE, Map.of(), NO_USAGE);
        var later = PricingEngine.price(
            new PricingContext(UUID.randomUUID(), true, BUSINESS, LOCATION, List.of(Offers.dish(10_000)), 0, 0, List.of(), NOW.plus(Duration.ofDays(1)), ZoneOffset.UTC), promotions, NO_USAGE, Map.of(), NO_USAGE);

        assertThat(regular.discounts()).isEmpty();
        assertThat(newcomer.discounts()).singleElement().satisfies(discount -> assertThat(discount.label()).isEqualTo("First"));
        assertThat(later.discounts()).isEmpty();
    }

    @Test
    void aPausedOrEndedPromotionNeverApplies() {
        var paused = Offers.vendorPromotion(fixed(DiscountTarget.FOOD, 500));
        paused.pause(PromotionOwner.PLATFORM, "Checked by Naddina", NOW);
        var ended = Offers.vendorPromotion(fixed(DiscountTarget.FOOD, 500));
        ended.end(NOW);

        assertThat(price(order(10_000, 0, 0), List.of(paused, ended)).discounts()).isEmpty();
    }

    @Test
    void promotionLimitsPerCustomerTotalAndBudget() {
        var details = new PromotionDetails(null, "Limited", null, PromotionScope.PLATFORM_WIDE, List.of(), PromotionAudience.EVERYONE, fixed(DiscountTarget.FOOD, 1_000), Funding.platform(), 1, 100, 5_000L, Offers.OPEN, 0, PromotionOccasion.OTHER, PromotionSelection.wholeMenu(), null, null);
        var promotion = Offers.with(details, PromotionOwner.PLATFORM);
        var context = order(10_000, 0, 0);

        var customerUsed = PricingEngine.price(context, List.of(promotion), Map.of(promotion.id(), new OfferUsage(5, 1, 1_000)), Map.of(), NO_USAGE);
        var allUsed = PricingEngine.price(context, List.of(promotion), Map.of(promotion.id(), new OfferUsage(100, 0, 3_000)), Map.of(), NO_USAGE);
        var budgetGone = PricingEngine.price(context, List.of(promotion), Map.of(promotion.id(), new OfferUsage(5, 0, 5_000)), Map.of(), NO_USAGE);
        var budgetLast = PricingEngine.price(context, List.of(promotion), Map.of(promotion.id(), new OfferUsage(4, 0, 4_400)), Map.of(), NO_USAGE);

        assertThat(customerUsed.discounts()).isEmpty();
        assertThat(allUsed.discounts()).isEmpty();
        assertThat(budgetGone.discounts()).isEmpty();
        assertThat(budgetLast.totalDiscount()).isEqualTo(600);
    }

    @Test
    void theInvariantsHoldForAnyOrderAndAnyOffers() {
        var random = new Random(20261010);
        for (var round = 0; round < 2_000; round++) {
            var food = random.nextInt(60_000);
            var delivery = random.nextInt(3_000);
            var commission = Math.round(food * 0.15f);
            var promotions = new java.util.ArrayList<Promotion>();
            var coupons = new java.util.ArrayList<Coupon>();
            var codes = new java.util.ArrayList<String>();
            for (var offer = 0; offer < random.nextInt(5); offer++) {
                var target = DiscountTarget.values()[random.nextInt(3)];
                var terms = random.nextBoolean()
                    ? percent(target, 1 + random.nextInt(10_000))
                    : fixed(target, 1 + random.nextInt(30_000));
                var funding = random.nextBoolean() ? Funding.platform() : new Funding(FundingParty.SPLIT, 1 + random.nextInt(9_999));
                var details = Offers.details(terms, funding, PromotionScope.PLATFORM_WIDE, List.of());
                promotions.add(Offers.consentedPromotion(details));
                var code = "CODE" + round + offer;
                coupons.add(Offers.consentedCoupon(Offers.couponDetails(code, terms, funding)));
                codes.add(code);
            }
            var context = new PricingContext(UUID.randomUUID(), random.nextBoolean(), BUSINESS, LOCATION, List.of(Offers.dish(food)), delivery, commission, codes, NOW, ZoneOffset.UTC);

            var byCode = new java.util.HashMap<String, Coupon>();
            coupons.forEach(coupon -> byCode.put(coupon.code(), coupon));
            var priced = PricingEngine.price(context, promotions, NO_USAGE, byCode, NO_USAGE);

            for (var target : DiscountTarget.values()) {
                assertThat(priced.discountOn(target)).isBetween(0L, context.baseOf(target));
            }
            priced.discounts().forEach(discount -> assertThat(discount.platformFunded() + discount.vendorFunded()).isEqualTo(discount.amount()));
            assertThat(priced.platformFunded() + priced.vendorFunded()).isEqualTo(priced.totalDiscount());
            assertThat(priced.total()).isEqualTo(context.undiscountedTotal() - priced.totalDiscount());
            assertThat(priced.total()).isGreaterThanOrEqualTo(Math.min(1, context.undiscountedTotal()));
            assertThat(PricingEngine.price(context, promotions, NO_USAGE, byCode, NO_USAGE)).isEqualTo(priced);
        }
    }
}
