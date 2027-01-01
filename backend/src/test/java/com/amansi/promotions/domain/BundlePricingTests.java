package com.amansi.promotions.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.Set;
import java.util.UUID;

import static com.amansi.promotions.domain.Offers.dishDetails;
import static com.amansi.promotions.domain.Offers.dishPromotion;
import static com.amansi.promotions.domain.Offers.fixed;
import static com.amansi.promotions.domain.Offers.oneFree;
import static com.amansi.promotions.domain.Offers.orderOf;
import static com.amansi.promotions.domain.Offers.percent;
import static com.amansi.promotions.domain.Offers.setPrice;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalArgumentException;

class BundlePricingTests {

    private final UUID rice = UUID.randomUUID();
    private final UUID juice = UUID.randomUUID();
    private final UUID cake = UUID.randomUUID();

    private static PricedOrder price(List<OrderedDish> dishes, Promotion... promotions) {
        return PricingEngine.price(orderOf(dishes, 0, 0), List.of(promotions), Map.of(), Map.of(), Map.of());
    }

    private static OrderedDish ordered(UUID dish, int quantity, long price) {
        return new OrderedDish(dish, Set.of(), quantity, price);
    }

    private static OrderedDish withOptions(UUID dish, int quantity, long price, long options) {
        return new OrderedDish(dish, Set.of(), quantity, price + options, price);
    }

    @ParameterizedTest
    @CsvSource({"1, 0", "2, 2500", "3, 2500", "4, 5000", "5, 5000"})
    void oneOfEveryTwoOfTheSameDishIsFree(int quantity, long saved) {
        assertThat(price(List.of(ordered(rice, quantity, 2_500)), dishPromotion(oneFree(), rice)).totalDiscount()).isEqualTo(saved);
    }

    @Test
    void twoDifferentDishesAreNotAPair() {
        var promotion = dishPromotion(oneFree(), rice, juice);

        assertThat(price(List.of(ordered(rice, 1, 2_500), ordered(juice, 1, 1_000)), promotion).totalDiscount()).isZero();
    }

    @Test
    void theCheaperOneIsFreeWhenTheSameDishHasDifferentOptions() {
        var promotion = dishPromotion(oneFree(), rice);

        var priced = price(List.of(withOptions(rice, 2, 2_500, 500), ordered(rice, 1, 2_500), withOptions(rice, 1, 2_500, 200)), promotion);

        assertThat(priced.lineDiscounts()).containsExactly(
            new LineDiscount(1, promotion.id(), 2_500), new LineDiscount(2, promotion.id(), 2_700));
    }

    @Test
    void aGroupMakesEachOfItsDishesOneBoughtOneFree() {
        var drinks = UUID.randomUUID();
        var promotion = Offers.with(dishDetails(oneFree(), PromotionSelection.groups(List.of(drinks)), null), PromotionOwner.VENDOR);

        var priced = price(
            List.of(new OrderedDish(juice, Set.of(drinks), 2, 1_000), new OrderedDish(cake, Set.of(drinks), 1, 800)), promotion);

        assertThat(priced.lineDiscounts()).containsExactly(new LineDiscount(0, promotion.id(), 1_000));
    }

    @Test
    void aSetMenuCostsItsPriceAndItsSavingIsSharedBetweenItsDishes() {
        var promotion = dishPromotion(setPrice(5_000), rice, juice, cake);

        var priced = price(List.of(ordered(rice, 1, 4_000), ordered(juice, 1, 1_000), ordered(cake, 1, 1_500)), promotion);

        assertThat(priced.total()).isEqualTo(5_000);
        assertThat(priced.lineDiscounts()).containsExactly(
            new LineDiscount(0, promotion.id(), 923), new LineDiscount(1, promotion.id(), 230), new LineDiscount(2, promotion.id(), 347));
    }

    @Test
    void paidOptionsAreAddedToThePriceOfTheSetMenu() {
        var promotion = dishPromotion(setPrice(4_000), rice, juice);

        assertThat(price(List.of(withOptions(rice, 1, 4_000, 500), ordered(juice, 1, 1_000)), promotion).total()).isEqualTo(4_500);
    }

    @Test
    void aSetMenuNeedsAllItsDishesAndCountsAsOftenAsItIsComplete() {
        var promotion = dishPromotion(setPrice(4_000), rice, juice);

        assertThat(price(List.of(ordered(rice, 2, 4_000)), promotion).totalDiscount()).isZero();
        assertThat(price(List.of(ordered(rice, 1, 4_000), ordered(juice, 3, 1_000)), promotion).total()).isEqualTo(6_000);
        assertThat(price(List.of(ordered(rice, 2, 4_000), ordered(juice, 2, 1_000)), promotion).total()).isEqualTo(8_000);
    }

    @Test
    void aSetMenuThatNoLongerSavesAnythingDoesNotApply() {
        var promotion = dishPromotion(setPrice(5_000), rice, juice);

        assertThat(price(List.of(ordered(rice, 1, 3_000), ordered(juice, 1, 1_000)), promotion).totalDiscount()).isZero();
    }

    @Test
    void aSetMenuNeverTakesMoreThanSeventyPercentOfItsDishes() {
        var promotion = dishPromotion(setPrice(100), rice, juice);

        assertThat(price(List.of(ordered(rice, 1, 4_000), ordered(juice, 1, 1_000)), promotion).totalDiscount()).isEqualTo(3_500);
    }

    @Test
    void theLargerSavingOnTheSameDishesIsGiven() {
        var menu = dishPromotion(setPrice(4_500), rice, juice);
        var half = dishPromotion(percent(DiscountTarget.FOOD, 5_000), rice);
        var little = dishPromotion(percent(DiscountTarget.FOOD, 500), rice, juice, cake);
        var dishes = List.of(ordered(rice, 1, 4_000), ordered(juice, 1, 1_000), ordered(cake, 1, 1_000));

        assertThat(price(dishes, menu, half).lineDiscounts()).containsExactly(new LineDiscount(0, half.id(), 2_000));
        assertThat(price(dishes, menu, little).lineDiscounts()).containsExactly(
            new LineDiscount(0, menu.id(), 400), new LineDiscount(1, menu.id(), 100), new LineDiscount(2, little.id(), 50));
    }

    @Test
    void whatIsLeftOfABudgetLimitsTheFreeDish() {
        var promotion = Offers.with(dishDetails(oneFree(), PromotionSelection.dishes(List.of(rice)), 3_000L), PromotionOwner.VENDOR);
        var usage = Map.of(promotion.id(), new OfferUsage(1, 0, 2_500));

        var priced = PricingEngine.price(
            orderOf(List.of(ordered(rice, 2, 2_500)), 0, 0), List.of(promotion), usage, Map.of(), Map.of());

        assertThat(priced.totalDiscount()).isEqualTo(500);
    }

    @Test
    void bothNeedChosenDishesAndASetMenuAtLeastTwo() {
        assertThatIllegalArgumentException().isThrownBy(() -> dishDetails(oneFree(), PromotionSelection.wholeMenu(), null));
        assertThatIllegalArgumentException().isThrownBy(
            () -> dishDetails(setPrice(5_000), PromotionSelection.dishes(List.of(rice)), null));
        assertThatIllegalArgumentException().isThrownBy(
            () -> dishDetails(setPrice(5_000), PromotionSelection.groups(List.of(rice, juice)), null));
        assertThatIllegalArgumentException().isThrownBy(
            () -> new DiscountTerms(DiscountTarget.FOOD, DiscountKind.ONE_FREE, 2, null, null));
    }

    @Test
    void aCouponIsNeverAFreeDishOrASetMenu() {
        assertThatIllegalArgumentException().isThrownBy(() -> Offers.couponDetails("FREE1", oneFree(), Funding.platform()));
        assertThatIllegalArgumentException().isThrownBy(() -> Offers.couponDetails("MENU1", setPrice(5_000), Funding.platform()));
    }

    @Test
    void theLinesAlwaysAddUpAndNewOffersNeverRaiseThePrice() {
        var random = new Random(20270102);
        for (var round = 0; round < 2_000; round++) {
            var menu = List.of(rice, juice, cake, UUID.randomUUID());
            var lines = new ArrayList<OrderedDish>();
            for (var line = 0; line <= random.nextInt(6); line++) {
                lines.add(withOptions(menu.get(random.nextInt(4)), 1 + random.nextInt(5), random.nextInt(9_000), random.nextInt(900)));
            }
            var simple = List.of(
                dishPromotion(percent(DiscountTarget.FOOD, 1 + random.nextInt(7_000)), menu.get(random.nextInt(4))),
                dishPromotion(fixed(DiscountTarget.FOOD, 1 + random.nextInt(4_000)), menu.get(random.nextInt(4))));
            var all = new ArrayList<Promotion>(simple);
            all.add(dishPromotion(oneFree(), menu.get(random.nextInt(4)), menu.get(random.nextInt(4))));
            all.add(dishPromotion(setPrice(1 + random.nextInt(15_000)), rice, juice));
            all.add(Offers.with(
                dishDetails(setPrice(1 + random.nextInt(15_000)), PromotionSelection.dishes(List.of(juice, cake)), 1L + random.nextInt(5_000)),
                PromotionOwner.VENDOR));
            var context = orderOf(lines, 500, 900);

            var priced = PricingEngine.price(context, all, Map.of(), Map.of(), Map.of());
            var before = PricingEngine.price(context, simple, Map.of(), Map.of(), Map.of());

            var perOffer = new HashMap<UUID, Long>();
            priced.lineDiscounts().forEach(line -> {
                assertThat(line.amount()).isBetween(1L, lines.get(line.line()).total());
                perOffer.merge(line.promotionId(), line.amount(), Long::sum);
            });
            assertThat(priced.lineDiscounts()).extracting(LineDiscount::line).doesNotHaveDuplicates();
            priced.discounts().forEach(discount -> assertThat(perOffer.remove(discount.sourceId())).isEqualTo(discount.amount()));
            assertThat(perOffer).isEmpty();
            assertThat(priced.vendorFunded() * 10).isLessThanOrEqualTo(context.foodSubtotal() * 7);
            assertThat(priced.total()).isLessThanOrEqualTo(before.total());
            assertThat(PricingEngine.price(context, all, Map.of(), Map.of(), Map.of())).isEqualTo(priced);
        }
    }
}
