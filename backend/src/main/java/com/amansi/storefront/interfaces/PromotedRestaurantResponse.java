package com.amansi.storefront.interfaces;

import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record PromotedRestaurantResponse(
    UUID locationId, UUID businessId, String name, @Nullable String logoUrl, @Nullable String coverImageUrl, @Nullable Double distanceMeters) {

    static PromotedRestaurantResponse from(PublicLocation place) {
        return new PromotedRestaurantResponse(
            place.id(), place.businessId(), place.businessDisplayName(), place.businessLogoUrl(), place.businessCoverImageUrl(),
            place.distanceMeters());
    }
}
