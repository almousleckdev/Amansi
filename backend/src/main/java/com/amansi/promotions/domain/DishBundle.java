package com.amansi.promotions.domain;

import java.util.Collections;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Stream;

record DishBundle(Set<UUID> dishes, List<LineDiscount> lines) {

    static List<DishBundle> of(Promotion promotion, List<OrderedDish> ordered) {
        var bundles = switch (promotion.terms().kind()) {
            case ONE_FREE -> ordered.stream()
                .filter(promotion.selection()::covers)
                .map(OrderedDish::productId)
                .distinct()
                .map(dish -> new DishBundle(Set.of(dish), OneFreeDish.linesOf(promotion.id(), dish, ordered)));
            case SET_PRICE -> Stream.of(new DishBundle(
                Set.copyOf(promotion.selection().itemIds()),
                SetMenu.linesOf(promotion.id(), promotion.selection().itemIds(), promotion.terms().value(), ordered)));
            case PERCENTAGE, FIXED -> Stream.<DishBundle>empty();
        };
        return bundles.filter(bundle -> !bundle.lines().isEmpty()).toList();
    }

    boolean sharesNoDishWith(List<DishBundle> others) {
        return others.stream().allMatch(other -> Collections.disjoint(other.dishes, dishes));
    }
}
