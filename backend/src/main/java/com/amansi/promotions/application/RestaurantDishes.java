package com.amansi.promotions.application;

import com.amansi.catalog.application.DishPrice;
import com.amansi.catalog.application.DishPriceQueryService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.promotions.domain.DiscountKind;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.domain.PromotionDetails;
import com.amansi.promotions.domain.PromotionSelection;
import com.amansi.promotions.domain.RestaurantDiscountLimit;
import com.amansi.promotions.domain.SelectionKind;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class RestaurantDishes {

    private static final Duration PRICE_REST = Duration.ofDays(7);

    private final DishPriceQueryService prices;
    private final Clock clock;

    RestaurantDishes(DishPriceQueryService prices, Clock clock) {
        this.prices = prices;
        this.clock = clock;
    }

    void requireOwn(UUID businessId, PromotionSelection selection) {
        if (selection.isWholeMenu()) {
            return;
        }
        var menu = prices.of(businessId);
        var own = selection.kind() == SelectionKind.GROUPS
            ? menu.groupIds() : menu.dishes().stream().map(DishPrice::productId).collect(Collectors.toSet());
        if (!own.containsAll(selection.itemIds())) {
            throw new ResourceNotFoundException("one of the dishes or groups is not on your menu");
        }
    }

    void requirePublishable(UUID businessId, PromotionDetails details) {
        var dishes = coveredBy(businessId, details.selection());
        requireDishAndFairAmount(details, dishes);
        var raised = recentlyRaised(dishes);
        if (!raised.isEmpty()) {
            throw new ConflictException(
                "the price of a dish was raised in the last 7 days", "DISH_PRICE_RAISED_RECENTLY", Map.of("dishes", raised));
        }
    }

    void requireDishAndFairAmount(PromotionDetails details, List<DishPrice> dishes) {
        if (details.selection().isWholeMenu()) {
            return;
        }
        if (dishes.isEmpty()) {
            throw new DomainException("there is no dish in this promotion", "PROMOTION_WITHOUT_DISH");
        }
        var terms = details.terms();
        if (terms.kind() == DiscountKind.SET_PRICE) {
            requireFairMenu(details, dishes);
        }
        if (terms.kind() == DiscountKind.FIXED && dishes.stream().anyMatch(dish -> terms.value() > RestaurantDiscountLimit.of(dish.price()))) {
            throw new DomainException("the discount is more than 70% of the price of a dish", "DISCOUNT_TOO_HIGH");
        }
    }

    private static void requireFairMenu(PromotionDetails details, List<DishPrice> dishes) {
        if (dishes.size() < details.selection().itemIds().size()) {
            throw new DomainException("a dish of the set menu is not on sale", "SET_MENU_DISH_MISSING");
        }
        var separately = dishes.stream().mapToLong(DishPrice::price).sum();
        var price = details.terms().value();
        if (price >= separately) {
            throw new DomainException("the set menu must cost less than its dishes", "SET_MENU_NOT_CHEAPER");
        }
        if (separately - price > RestaurantDiscountLimit.of(separately)) {
            throw new DomainException("the discount is more than 70% of the price of the dishes", "DISCOUNT_TOO_HIGH");
        }
    }

    List<DishPrice> coveredBy(UUID businessId, PromotionSelection selection) {
        return prices.of(businessId).dishes().stream().filter(dish -> selection.covers(orderedOnce(dish))).toList();
    }

    List<String> recentlyRaised(List<DishPrice> dishes) {
        var since = clock.instant().minus(PRICE_REST);
        return dishes.stream()
            .filter(dish -> dish.raisedAt() != null && dish.raisedAt().isAfter(since))
            .map(DishPrice::name)
            .toList();
    }

    static OrderedDish orderedOnce(DishPrice dish) {
        return new OrderedDish(dish.productId(), dish.groupIds(), 1, dish.price());
    }
}
