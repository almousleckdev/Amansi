package com.amansi.promotions.domain;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

final class DiscountPurse {

    private final Map<UUID, Long> budgets = new HashMap<>();
    private final List<LineDiscount> given = new ArrayList<>();
    private long restaurantLeft;

    DiscountPurse(PricingContext context, List<Promotion> promotions, Map<UUID, OfferUsage> usage) {
        restaurantLeft = RestaurantDiscountLimit.of(context.foodSubtotal());
        promotions.forEach(promotion -> budgets.put(
            promotion.id(), promotion.budgetLeft(usage.getOrDefault(promotion.id(), OfferUsage.NONE))));
    }

    long affordable(UUID promotionId, long amount) {
        return Math.min(amount, Math.min(budgets.getOrDefault(promotionId, 0L), restaurantLeft));
    }

    void give(LineDiscount wanted) {
        var amount = affordable(wanted.promotionId(), wanted.amount());
        if (amount > 0) {
            given.add(new LineDiscount(wanted.line(), wanted.promotionId(), amount));
            budgets.merge(wanted.promotionId(), -amount, Long::sum);
            restaurantLeft -= amount;
        }
    }

    List<LineDiscount> given() {
        return given.stream().sorted(Comparator.comparingInt(LineDiscount::line)).toList();
    }
}
