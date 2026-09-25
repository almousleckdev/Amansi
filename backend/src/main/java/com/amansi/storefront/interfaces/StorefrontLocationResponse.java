package com.amansi.storefront.interfaces;

import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record StorefrontLocationResponse(
    UUID id,
    String name,
    String address,
    String city,
    String province,
    Business business,
    String availability,
    @Nullable Instant nextOpensAt,
    @Nullable Double distanceMeters,
    @Nullable Boolean deliverable,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public record Business(UUID id, String displayName, @Nullable String logoUrl, String type) {
    }

    public static StorefrontLocationResponse from(PublicLocation location) {
        return new StorefrontLocationResponse(
            location.id(), location.name(), location.address(), location.city(), location.province(),
            new Business(location.businessId(), location.businessDisplayName(), location.businessLogoUrl(),
                location.businessType().name()),
            location.availability(), location.nextOpensAt(), location.distanceMeters(), location.deliverable(),
            location.canOrder(), location.cannotOrderReason());
    }
}
