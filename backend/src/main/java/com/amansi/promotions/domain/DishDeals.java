package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

final class DishDeals {

    private final List<Promotion> promotions;
    private final List<LineDiscount> lines;

    private DishDeals(List<Promotion> promotions, List<LineDiscount> lines) {
        this.promotions = promotions;
        this.lines = lines;
    }

    static DishDeals best(PricingContext context, List<Promotion> eligible, Map<UUID, OfferUsage> usage) {
        var ranked = eligible.stream()
            .filter(promotion -> !promotion.selection().isWholeMenu())
            .sorted(Comparator.comparingInt(Promotion::priority).reversed().thenComparing(Promotion::id))
            .toList();
        var budgets = new HashMap<UUID, Long>();
        ranked.forEach(promotion -> budgets.put(promotion.id(), promotion.budgetLeft(usage.getOrDefault(promotion.id(), OfferUsage.NONE))));
        var restaurantLeft = RestaurantDiscountLimit.of(context.foodSubtotal());
        var lines = new ArrayList<LineDiscount>();
        for (var index = 0; index < context.dishes().size(); index++) {
            var line = bestOn(index, context.dishes().get(index), ranked, budgets, restaurantLeft);
            if (line != null) {
                lines.add(line);
                budgets.merge(line.promotionId(), -line.amount(), Long::sum);
                restaurantLeft -= line.amount();
            }
        }
        return new DishDeals(ranked, lines);
    }

    private static @Nullable LineDiscount bestOn(
            int index, OrderedDish dish, List<Promotion> ranked, Map<UUID, Long> budgets, long restaurantLeft) {
        LineDiscount best = null;
        for (var promotion : ranked) {
            if (!promotion.selection().covers(dish)) {
                continue;
            }
            var amount = Math.min(
                DishDiscount.on(dish, promotion.terms()), Math.min(budgets.getOrDefault(promotion.id(), 0L), restaurantLeft));
            if (amount > (best == null ? 0 : best.amount())) {
                best = new LineDiscount(index, promotion.id(), amount);
            }
        }
        return best;
    }

    long total() {
        return lines.stream().mapToLong(LineDiscount::amount).sum();
    }

    List<Candidate> candidates() {
        return promotions.stream()
            .map(promotion -> Candidate.of(promotion, amountOf(promotion.id())))
            .filter(candidate -> candidate.amount() > 0)
            .toList();
    }

    List<LineDiscount> linesOf(List<AppliedDiscount> applied) {
        var given = applied.stream().map(AppliedDiscount::sourceId).toList();
        return lines.stream().filter(line -> given.contains(line.promotionId())).toList();
    }

    private long amountOf(UUID promotionId) {
        return lines.stream().filter(line -> line.promotionId().equals(promotionId)).mapToLong(LineDiscount::amount).sum();
    }
}
