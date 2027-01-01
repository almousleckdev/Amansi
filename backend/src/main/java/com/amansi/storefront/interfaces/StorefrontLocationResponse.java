package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.StorefrontLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record StorefrontLocationResponse(
    UUID id,
    String name,
    String address,
    String city,
    String province,
    double latitude,
    double longitude,
    String phoneNumber,
    List<StorefrontLocationHoursResponse> openingHours,
    StorefrontLocationBusinessResponse business,
    String availability,
    @Nullable Instant nextOpensAt,
    @Nullable Double distanceMeters,
    @Nullable Boolean deliverable,
    boolean canOrder,
    @Nullable String cannotOrderReason,
    @Nullable StorefrontLocationRatingResponse rating,
    boolean acceptsBookings,
    List<StorefrontPreviewProductResponse> previewProducts,
    @Nullable Instant newSince) {

    public static StorefrontLocationResponse from(StorefrontLocation storefrontLocation) {
        var location = storefrontLocation.location();
        return new StorefrontLocationResponse(
            location.id(), location.name(), location.address(), location.city(), location.province(),
            location.latitude(), location.longitude(), location.businessPhoneNumber(),
            location.openingHours().stream()
                .map(hours -> new StorefrontLocationHoursResponse(hours.day().name(), hours.opensAt(), hours.closesAt()))
                .toList(),
            new StorefrontLocationBusinessResponse(location.businessId(), location.businessDisplayName(), location.businessLogoUrl(),
                location.businessCoverImageUrl(), location.businessType().name()),
            location.availability(), location.nextOpensAt(), location.distanceMeters(), location.deliverable(),
            location.canOrder(), location.cannotOrderReason(), StorefrontLocationRatingResponse.of(storefrontLocation.rating()),
            location.acceptsBookings(),
            storefrontLocation.previews().stream().map(StorefrontPreviewProductResponse::from).toList(),
            location.newSince());
    }
}
