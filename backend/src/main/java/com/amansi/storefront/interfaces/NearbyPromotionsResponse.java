package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.NearbyPromotions;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record NearbyPromotionsResponse(
    List<PromotedDishResponse> nearby, List<PromotedDishResponse> lowPrices, @Nullable StorefrontMenuPriceResponse lowPriceLimit) {

    static NearbyPromotionsResponse from(NearbyPromotions promotions) {
        var limit = promotions.lowPriceLimit();
        return new NearbyPromotionsResponse(
            promotions.nearby().stream().map(PromotedDishResponse::from).toList(),
            promotions.lowPrices().stream().map(PromotedDishResponse::from).toList(),
            limit == null ? null : StorefrontMenuPriceResponse.from(limit));
    }
}
