package com.amansi.storefront.application;

import com.amansi.storefront.domain.NewsKind;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

record FoundNews(NewsKind kind, UUID subjectId, PublicLocation place, @Nullable String promotionName) {

    RestaurantNews to(UUID customerId) {
        return new RestaurantNews(customerId, kind, place.id(), place.businessDisplayName(), promotionName);
    }
}
