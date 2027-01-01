package com.amansi.storefront.application;

import com.amansi.catalog.application.PublicDish;
import com.amansi.promotions.application.DishOffer;
import com.amansi.vendormanagement.application.PublicLocation;

import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Set;
import java.util.UUID;

public record PromotedDish(PublicLocation place, PublicDish dish, DishOffer offer) {

    private static final int PER_RESTAURANT = 2;

    static List<PromotedDish> recommended(List<PromotedDish> dishes, Set<UUID> knownRestaurants, int limit) {
        var shown = new HashMap<UUID, Integer>();
        return dishes.stream()
            .sorted(Comparator
                .comparing((PromotedDish promoted) -> !knownRestaurants.contains(promoted.place().businessId()))
                .thenComparing(Comparator.comparingLong((PromotedDish promoted) -> promoted.offer().saving()).reversed())
                .thenComparing(PromotedDish::distance)
                .thenComparing(promoted -> promoted.dish().id()))
            .filter(promoted -> shown.merge(promoted.place().businessId(), 1, Integer::sum) <= PER_RESTAURANT)
            .limit(limit)
            .toList();
    }

    private double distance() {
        return place.distanceMeters() == null ? Double.MAX_VALUE : place.distanceMeters();
    }
}
