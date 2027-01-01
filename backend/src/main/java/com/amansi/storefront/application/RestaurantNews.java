package com.amansi.storefront.application;

import com.amansi.storefront.domain.NewsKind;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record RestaurantNews(
    UUID customerId, NewsKind kind, UUID locationId, String businessName, @Nullable String promotionName) {
}
