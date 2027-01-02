package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.orderOf;
import static com.amansi.promotions.domain.Offers.percent;
import static org.assertj.core.api.Assertions.assertThat;

class LoyaltyGiftPricingTests {

    private static final UUID RICE = UUID.randomUUID();
    private static final OfferedDish GIFT = new OfferedDish(UUID.randomUUID(), RICE, "Riz au gras");

    private static PricedOrder price(List<OrderedDish> dishes, List<Promotion> promotions, Coupon... coupons) {
        var byCode = Arrays.stream(coupons).collect(Collectors.toMap(Coupon::code, Function.identity()));
        return PricingEngine.price(
            orderOf(dishes, 1_000, 1_500, byCode.keySet().toArray(String[]::new)), promotions, Map.of(), byCode, Map.of(),
            GIFT);
    }

    private static OrderedDish rice(int quantity) {
        return new OrderedDish(RICE, Set.of(), quantity, 3_000, 2_500);
    }

    @Test
    void oneDishIsFreeAndItsPaidOptionsStayPaid() {
        var priced = price(List.of(rice(2)), List.of());

        assertThat(priced.discounts()).singleElement().satisfies(discount -> {
            assertThat(discount.source()).isEqualTo(DiscountSource.LOYALTY);
            assertThat(discount.sourceId()).isEqualTo(GIFT.giftId());
            assertThat(discount.label()).isEqualTo("Riz au gras");
            assertThat(discount.amount()).isEqualTo(2_500);
            assertThat(discount.vendorFunded()).isEqualTo(2_500);
        });
        assertThat(priced.total()).isEqualTo(6_000);
        assertThat(priced.gift().state()).isEqualTo(GiftState.USED);
        assertThat(priced.limits()).isEmpty();
    }

    @Test
    void theGiftWaitsWhenTheDishIsNotInTheOrder() {
        var priced = price(List.of(Offers.dish(5_000)), List.of());

        assertThat(priced.discounts()).isEmpty();
        assertThat(priced.gift().state()).isEqualTo(GiftState.DISH_NOT_ORDERED);
    }

    @Test
    void theGiftNeverGoesOverSeventyPercentOfTheFood() {
        var tooSmall = price(List.of(rice(1)), List.of());
        assertThat(tooSmall.discounts()).isEmpty();
        assertThat(tooSmall.gift().state()).isEqualTo(GiftState.NOT_ENOUGH_FOOD);
        assertThat(tooSmall.gift().missingFood()).isEqualTo(572);

        assertThat(price(List.of(rice(1), Offers.dish(571)), List.of()).gift().isUsed()).isFalse();
        assertThat(price(List.of(rice(1), Offers.dish(572)), List.of()).gift().isUsed()).isTrue();
    }

    @Test
    void aGiftIsNotCombinedWithACoupon() {
        var small = Offers.platformCoupon("SAVE500", fixed(DiscountTarget.FOOD, 500));
        var withGift = price(List.of(rice(2)), List.of(), small);
        assertThat(withGift.totalDiscount()).isEqualTo(2_500);
        assertThat(withGift.rejectedCodes())
            .containsExactly(new RejectedCode("SAVE500", CouponRejection.CANNOT_COMBINE));

        var large = Offers.platformCoupon("SAVE3000", fixed(DiscountTarget.FOOD, 3_000));
        var withCoupon = price(List.of(rice(2)), List.of(), large);
        assertThat(withCoupon.discounts()).singleElement()
            .satisfies(discount -> assertThat(discount.source()).isEqualTo(DiscountSource.COUPON));
        assertThat(withCoupon.gift().state()).isEqualTo(GiftState.BETTER_DISCOUNT);
    }

    @Test
    void aPromotionAppliesToTheOtherDishesAndNotToTheFreeOne() {
        var priced = price(
            List.of(rice(2), Offers.dish(4_000)), List.of(Offers.dishPromotion(percent(DiscountTarget.FOOD, 1_000), RICE)));

        assertThat(priced.gift().isUsed()).isTrue();
        assertThat(priced.totalDiscount()).isEqualTo(2_500 + 300);
        assertThat(priced.lineDiscounts()).singleElement().satisfies(line -> assertThat(line.amount()).isEqualTo(300));
    }

    @Test
    void theGiftIsKeptWhenAPromotionAlreadySavesAsMuch() {
        var priced = price(
            List.of(rice(2)), List.of(Offers.dishPromotion(percent(DiscountTarget.FOOD, 5_000), RICE)));

        assertThat(priced.totalDiscount()).isEqualTo(4_000);
        assertThat(priced.gift().isUsed()).isTrue();
        var almostFree = price(
            List.of(rice(1), Offers.dish(4_000)), List.of(Offers.vendorPromotion(percent(DiscountTarget.FOOD, 7_000))));
        assertThat(almostFree.gift().state()).isEqualTo(GiftState.BETTER_DISCOUNT);
        assertThat(almostFree.totalDiscount()).isEqualTo(4_900);
    }

    @Test
    void theGiftAndThePromotionsTogetherStayUnderSeventyPercent() {
        var priced = price(
            List.of(rice(1), Offers.dish(2_000)), List.of(Offers.vendorPromotion(percent(DiscountTarget.FOOD, 6_000))));

        assertThat(priced.gift().isUsed()).isTrue();
        assertThat(priced.vendorFunded()).isEqualTo(3_500);
    }
}
