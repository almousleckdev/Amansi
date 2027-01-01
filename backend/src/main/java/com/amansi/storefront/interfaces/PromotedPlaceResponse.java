package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.PromotedPlace;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record PromotedPlaceResponse(
    PromotedRestaurantResponse restaurant, String kind, long value, @Nullable Long minimumOrder, Instant until) {

    static PromotedPlaceResponse from(PromotedPlace promoted) {
        var offer = promoted.offer();
        return new PromotedPlaceResponse(
            PromotedRestaurantResponse.from(promoted.place()), offer.kind(), offer.value(), offer.minimumOrder(), offer.until());
    }
}
