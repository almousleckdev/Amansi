package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.PromotedDish;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record PromotedDishResponse(
    UUID id, String name, @Nullable String imageUrl, StorefrontMenuPriceResponse price, DishPromotionPriceResponse promotion,
    PromotedRestaurantResponse restaurant) {

    static PromotedDishResponse from(PromotedDish promoted) {
        var dish = promoted.dish();
        return new PromotedDishResponse(
            dish.id(), dish.name(), dish.imageUrl(), StorefrontMenuPriceResponse.from(dish.price()),
            DishPromotionPriceResponse.from(promoted.offer()), PromotedRestaurantResponse.from(promoted.place()));
    }
}
