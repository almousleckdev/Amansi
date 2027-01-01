package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;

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
        var possible = ranked.stream().flatMap(promotion -> DishBundle.of(promotion, context.dishes()).stream()).toList();
        var chosen = List.<DishBundle>of();
        var best = with(chosen, context, ranked, usage);
        for (var improved = true; improved;) {
            improved = false;
            var kept = chosen;
            for (var bundle : possible.stream().filter(candidate -> candidate.sharesNoDishWith(kept)).toList()) {
                var tried = Stream.concat(kept.stream(), Stream.of(bundle)).toList();
                var deals = with(tried, context, ranked, usage);
                if (deals.total() > best.total()) {
                    best = deals;
                    chosen = tried;
                    improved = true;
                }
            }
        }
        return best;
    }

    private static DishDeals with(
            List<DishBundle> bundles, PricingContext context, List<Promotion> ranked, Map<UUID, OfferUsage> usage) {
        var purse = new DiscountPurse(context, ranked, usage);
        bundles.forEach(bundle -> bundle.lines().forEach(purse::give));
        for (var index = 0; index < context.dishes().size(); index++) {
            var dish = context.dishes().get(index);
            if (bundles.stream().noneMatch(bundle -> bundle.dishes().contains(dish.productId()))) {
                var line = bestOn(index, dish, ranked, purse);
                if (line != null) {
                    purse.give(line);
                }
            }
        }
        return new DishDeals(ranked, purse.given());
    }

    private static @Nullable LineDiscount bestOn(int index, OrderedDish dish, List<Promotion> ranked, DiscountPurse purse) {
        LineDiscount best = null;
        for (var promotion : ranked) {
            if (!promotion.selection().covers(dish)) {
                continue;
            }
            var amount = purse.affordable(promotion.id(), DishDiscount.on(dish, promotion.terms()));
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
