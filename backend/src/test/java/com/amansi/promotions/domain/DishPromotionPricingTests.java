package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

import static com.amansi.promotions.domain.Offers.NOW;
import static com.amansi.promotions.domain.Offers.dishDetails;
import static com.amansi.promotions.domain.Offers.dishPromotion;
import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.orderOf;
import static com.amansi.promotions.domain.Offers.percent;
import static org.assertj.core.api.Assertions.assertThat;

class DishPromotionPricingTests {

    private static final Map<UUID, OfferUsage> NO_USAGE = Map.of();

    private final UUID rice = UUID.randomUUID();
    private final UUID fish = UUID.randomUUID();
    private final UUID grills = UUID.randomUUID();

    private static PricedOrder price(PricingContext context, List<Promotion> promotions, Coupon... coupons) {
        return price(context, promotions, NO_USAGE, coupons);
    }

    private static PricedOrder price(
            PricingContext context, List<Promotion> promotions, Map<UUID, OfferUsage> usage, Coupon... coupons) {
        var byCode = new HashMap<String, Coupon>();
        for (var coupon : coupons) {
            byCode.put(coupon.code(), coupon);
        }
        return PricingEngine.price(context, promotions, usage, byCode, NO_USAGE);
    }

    private static OrderedDish ordered(UUID dish, int quantity, long unitPrice, UUID... groups) {
        return new OrderedDish(dish, Set.of(groups), quantity, unitPrice);
    }

    @Test
    void onlyTheChosenDishIsDiscountedAndItsLineRemembersIt() {
        var promotion = dishPromotion(percent(DiscountTarget.FOOD, 2_000), fish);

        var priced = price(orderOf(List.of(ordered(rice, 1, 2_500), ordered(fish, 2, 6_500)), 1_000, 2_325), List.of(promotion));

        assertThat(priced.discounts()).singleElement().satisfies(discount -> {
            assertThat(discount.sourceId()).isEqualTo(promotion.id());
            assertThat(discount.amount()).isEqualTo(2_600);
            assertThat(discount.vendorFunded()).isEqualTo(2_600);
        });
        assertThat(priced.lineDiscounts()).containsExactly(new LineDiscount(1, promotion.id(), 2_600));
    }

    @Test
    void aGroupCoversEveryDishItHoldsWhenTheOrderIsPriced() {
        var promotion = Offers.with(
            dishDetails(percent(DiscountTarget.FOOD, 1_000), PromotionSelection.groups(List.of(grills)), null), PromotionOwner.VENDOR);

        var priced = price(
            orderOf(List.of(ordered(rice, 1, 2_500), ordered(fish, 1, 6_500, grills, UUID.randomUUID())), 0, 0), List.of(promotion));

        assertThat(priced.lineDiscounts()).containsExactly(new LineDiscount(1, promotion.id(), 650));
    }

    @Test
    void aFixedAmountIsTakenOffEachDishAndNeverMoreThanSeventyPercentOfIt() {
        var small = dishPromotion(fixed(DiscountTarget.FOOD, 500), fish);
        var large = dishPromotion(fixed(DiscountTarget.FOOD, 900), rice);

        var priced = price(orderOf(List.of(ordered(fish, 3, 6_500), ordered(rice, 2, 1_000)), 0, 0), List.of(small, large));

        assertThat(priced.lineDiscounts()).containsExactly(
            new LineDiscount(0, small.id(), 1_500), new LineDiscount(1, large.id(), 1_400));
    }

    @Test
    void aPercentageIsRoundedOncePerLine() {
        var promotion = dishPromotion(percent(DiscountTarget.FOOD, 1_500), rice);

        var priced = price(orderOf(List.of(ordered(rice, 3, 333)), 0, 0), List.of(promotion));

        assertThat(priced.totalDiscount()).isEqualTo(150);
    }

    @Test
    void theBetterOfTwoDiscountsOnADishIsGiven() {
        var tenPercent = dishPromotion(percent(DiscountTarget.FOOD, 1_000), rice, fish);
        var fiveHundred = dishPromotion(fixed(DiscountTarget.FOOD, 500), rice, fish);

        var priced = price(
            orderOf(List.of(ordered(rice, 1, 2_000), ordered(fish, 1, 8_000)), 0, 0), List.of(tenPercent, fiveHundred));

        assertThat(priced.lineDiscounts()).containsExactly(
            new LineDiscount(0, fiveHundred.id(), 500), new LineDiscount(1, tenPercent.id(), 800));
        assertThat(priced.discounts()).hasSize(2);
    }

    @Test
    void theLargerOfTheDishesAndTheWholeOrderIsGivenNeverBoth() {
        var dishes = dishPromotion(percent(DiscountTarget.FOOD, 3_000), fish);
        var order = Offers.vendorPromotion(percent(DiscountTarget.FOOD, 1_000));

        var mostlyFish = price(
            orderOf(List.of(ordered(fish, 1, 6_000), ordered(rice, 1, 2_000)), 0, 0), List.of(dishes, order));
        var mostlyRice = price(
            orderOf(List.of(ordered(fish, 1, 1_000), ordered(rice, 1, 9_000)), 0, 0), List.of(dishes, order));

        assertThat(mostlyFish.totalDiscount()).isEqualTo(1_800);
        assertThat(mostlyFish.lineDiscounts()).hasSize(1);
        assertThat(mostlyRice.discounts()).singleElement().satisfies(discount -> assertThat(discount.sourceId()).isEqualTo(order.id()));
        assertThat(mostlyRice.totalDiscount()).isEqualTo(1_000);
        assertThat(mostlyRice.lineDiscounts()).isEmpty();
    }

    @Test
    void whatIsLeftOfABudgetIsGivenLineByLine() {
        var promotion = Offers.with(
            dishDetails(percent(DiscountTarget.FOOD, 5_000), PromotionSelection.dishes(List.of(rice, fish)), 5_000L),
            PromotionOwner.VENDOR);
        var usage = Map.of(promotion.id(), new OfferUsage(3, 0, 3_500));

        var priced = price(
            orderOf(List.of(ordered(rice, 1, 2_000), ordered(fish, 1, 6_000)), 0, 0), List.of(promotion), usage);

        assertThat(priced.lineDiscounts()).containsExactly(
            new LineDiscount(0, promotion.id(), 1_000), new LineDiscount(1, promotion.id(), 500));
        assertThat(priced.totalDiscount()).isEqualTo(1_500);
    }

    @Test
    void aNearlySpentBudgetDoesNotHideABetterWholeOrderDiscount() {
        var dishes = Offers.with(
            dishDetails(percent(DiscountTarget.FOOD, 5_000), PromotionSelection.dishes(List.of(rice)), 5_000L), PromotionOwner.VENDOR);
        var order = Offers.vendorPromotion(percent(DiscountTarget.FOOD, 1_000));
        var usage = Map.of(dishes.id(), new OfferUsage(9, 0, 4_900));

        var priced = price(orderOf(List.of(ordered(rice, 1, 4_000)), 0, 0), List.of(dishes, order), usage);

        assertThat(priced.totalDiscount()).isEqualTo(400);
    }

    @Test
    void aRestaurantNeverPaysMoreThanSeventyPercentOfAnOrderItsCouponIncluded() {
        var promotion = dishPromotion(percent(DiscountTarget.FOOD, 6_000), rice);
        var coupon = Offers.vendorCoupon("AWA3000", fixed(DiscountTarget.FOOD, 3_000));
        var full = dishPromotion(percent(DiscountTarget.FOOD, 7_000), rice);

        var both = price(orderOf(List.of(ordered(rice, 1, 10_000)), 0, 0, "AWA3000"), List.of(promotion), coupon);
        var nothingLeft = price(orderOf(List.of(ordered(rice, 1, 10_000)), 0, 0, "AWA3000"), List.of(full), coupon);

        assertThat(both.vendorFunded()).isEqualTo(7_000);
        assertThat(nothingLeft.vendorFunded()).isEqualTo(7_000);
        assertThat(nothingLeft.rejectedCodes()).containsExactly(new RejectedCode("AWA3000", CouponRejection.NO_EFFECT));
    }

    @Test
    void aCouponFromNaddinaIsAddedToTheRestaurantsSeventyPercent() {
        var full = dishPromotion(percent(DiscountTarget.FOOD, 7_000), rice);
        var coupon = Offers.platformCoupon("NADDINA1", fixed(DiscountTarget.FOOD, 1_000));

        var priced = price(orderOf(List.of(ordered(rice, 1, 10_000)), 0, 0, "NADDINA1"), List.of(full), coupon);

        assertThat(priced.vendorFunded()).isEqualTo(7_000);
        assertThat(priced.platformFunded()).isEqualTo(1_000);
    }

    @Test
    void anOlderWholeOrderDiscountAboveTheLimitIsReducedToIt() {
        var details = Offers.details(percent(DiscountTarget.FOOD, 9_000), Funding.vendor(), PromotionScope.BUSINESS, List.of());
        var old = Promotion.restore(
            UUID.randomUUID(), PromotionOwner.VENDOR, Offers.BUSINESS, Offers.ADMIN, NOW,
            OfferLifecycle.restore(OfferStatus.ACTIVE, null, null, null, false, null), details, NOW);

        assertThat(price(Offers.order(10_000, 0, 0), List.of(old)).totalDiscount()).isEqualTo(7_000);
    }

    @Test
    void aReferralCouponIsStillNeverAddedToADishDiscount() {
        var promotion = dishPromotion(percent(DiscountTarget.FOOD, 1_000), rice);
        var customer = UUID.randomUUID();
        var coupon = Coupon.issueForReferral(
            customer, UUID.randomUUID(), Offers.ADMIN,
            new CouponDetails("REFERRAL1", null, null, fixed(DiscountTarget.FOOD, 1_500), Funding.platform(), Offers.OPEN, 1, 1, false), NOW);

        var coupled = price(contextOf(customer, 10_000, "REFERRAL1"), List.of(promotion), coupon);
        var dearer = price(contextOf(customer, 20_000, "REFERRAL1"), List.of(promotion), coupon);

        assertThat(coupled.lineDiscounts()).isEmpty();
        assertThat(coupled.totalDiscount()).isEqualTo(1_500);
        assertThat(dearer.totalDiscount()).isEqualTo(2_000);
        assertThat(dearer.rejectedCodes()).containsExactly(new RejectedCode("REFERRAL1", CouponRejection.CANNOT_COMBINE));
    }

    private PricingContext contextOf(UUID customer, long price, String code) {
        return new PricingContext(
            customer, false, Offers.BUSINESS, Offers.LOCATION, List.of(ordered(rice, 1, price)), 0, 0, List.of(code), NOW,
            ZoneOffset.UTC);
    }

    @Test
    void quietHoursCountTheMomentOfTheOrder() {
        var monday = Instant.parse("2026-10-05T00:00:00Z");
        var terms = percent(DiscountTarget.FOOD, 1_500);
        var hours = new PromotionHours(Set.of(DayOfWeek.MONDAY), LocalTime.of(15, 0), LocalTime.of(17, 0));
        var quiet = Offers.with(
            new PromotionDetails(
                null, "Quiet", null, PromotionScope.BUSINESS, List.of(), PromotionAudience.EVERYONE, terms, Funding.vendor(), null, null,
                null, new OfferWindow(monday, monday.plusSeconds(86_400)), 0, PromotionOccasion.QUIET_HOURS,
                PromotionSelection.wholeMenu(), hours, null),
            PromotionOwner.VENDOR);
        var dishes = List.of(ordered(rice, 1, 10_000));

        assertThat(price(Offers.orderAt(monday.plusSeconds(15 * 3_600 - 1), dishes, 0, 0), List.of(quiet)).totalDiscount()).isZero();
        assertThat(price(Offers.orderAt(monday.plusSeconds(15 * 3_600), dishes, 0, 0), List.of(quiet)).totalDiscount()).isEqualTo(1_500);
        assertThat(price(Offers.orderAt(monday.plusSeconds(17 * 3_600), dishes, 0, 0), List.of(quiet)).totalDiscount()).isZero();
    }

    @Test
    void theLinesAlwaysAddUpAndTheCustomerNeverPaysMoreThanWithoutDishOffers() {
        var random = new Random(20270101);
        for (var round = 0; round < 2_000; round++) {
            var menu = List.of(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID());
            var lines = new ArrayList<OrderedDish>();
            for (var line = 0; line <= random.nextInt(5); line++) {
                lines.add(ordered(menu.get(random.nextInt(4)), 1 + random.nextInt(4), random.nextInt(9_000), menu.get(random.nextInt(4))));
            }
            var dishOffers = new ArrayList<Promotion>();
            for (var offer = 0; offer < random.nextInt(5); offer++) {
                var terms = random.nextBoolean()
                    ? percent(DiscountTarget.FOOD, 1 + random.nextInt(7_000)) : fixed(DiscountTarget.FOOD, 1 + random.nextInt(5_000));
                var items = List.of(menu.get(random.nextInt(4)), menu.get(random.nextInt(4)));
                var selection = random.nextBoolean() ? PromotionSelection.dishes(items) : PromotionSelection.groups(items);
                dishOffers.add(Offers.with(
                    dishDetails(terms, selection, random.nextBoolean() ? null : 1L + random.nextInt(4_000)), PromotionOwner.VENDOR));
            }
            var orderOffer = Offers.vendorPromotion(percent(DiscountTarget.FOOD, 1 + random.nextInt(7_000)));
            var coupon = Offers.vendorCoupon("LUNCH", fixed(DiscountTarget.FOOD, 1 + random.nextInt(6_000)));
            var context = orderOf(lines, random.nextInt(2_000), random.nextInt(2_000), "LUNCH");
            var all = new ArrayList<Promotion>(dishOffers);
            all.add(orderOffer);

            var priced = price(context, all, coupon);
            var before = price(context, List.of(orderOffer), coupon);

            var perOffer = new HashMap<UUID, Long>();
            priced.lineDiscounts().forEach(line -> {
                assertThat(line.amount()).isBetween(1L, lines.get(line.line()).total());
                perOffer.merge(line.promotionId(), line.amount(), Long::sum);
            });
            priced.discounts().stream().filter(discount -> perOffer.containsKey(discount.sourceId()))
                .forEach(discount -> assertThat(perOffer.remove(discount.sourceId())).isEqualTo(discount.amount()));
            assertThat(perOffer).isEmpty();
            assertThat(priced.vendorFunded() * 10).isLessThanOrEqualTo(context.foodSubtotal() * 7);
            assertThat(priced.total()).isLessThanOrEqualTo(before.total());
            assertThat(price(context, all, coupon)).isEqualTo(priced);
        }
    }
}
