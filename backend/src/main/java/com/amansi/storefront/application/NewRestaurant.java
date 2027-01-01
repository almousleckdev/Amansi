package com.amansi.storefront.application;

import org.jspecify.annotations.Nullable;

public record NewRestaurant(StorefrontLocation location, @Nullable String category, NewRestaurantReason reason) {
}
