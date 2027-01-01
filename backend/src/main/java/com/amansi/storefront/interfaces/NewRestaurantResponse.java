package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.NewRestaurant;
import com.amansi.storefront.application.NewRestaurantReason;
import org.jspecify.annotations.Nullable;

public record NewRestaurantResponse(StorefrontLocationResponse location, @Nullable String category, NewRestaurantReason reason) {

    static NewRestaurantResponse from(NewRestaurant restaurant) {
        return new NewRestaurantResponse(
            StorefrontLocationResponse.from(restaurant.location()), restaurant.category(), restaurant.reason());
    }
}
