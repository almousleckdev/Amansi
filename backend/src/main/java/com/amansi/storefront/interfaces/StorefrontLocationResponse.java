package com.amansi.storefront.interfaces;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.storefront.application.StorefrontService.StorefrontLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalTime;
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
    List<Hours> openingHours,
    Business business,
    String availability,
    @Nullable Instant nextOpensAt,
    @Nullable Double distanceMeters,
    @Nullable Boolean deliverable,
    boolean canOrder,
    @Nullable String cannotOrderReason,
    @Nullable Rating rating,
    boolean acceptsBookings) {

    public record Business(
        UUID id, String displayName, @Nullable String logoUrl, @Nullable String coverImageUrl, String type) {
    }

    public record Hours(String day, LocalTime opensAt, LocalTime closesAt) {
    }

    public record Rating(double average, long count) {

        static @Nullable Rating of(RatingSummary summary) {
            return summary.hasReviews() ? new Rating(summary.average(), summary.count()) : null;
        }
    }

    public static StorefrontLocationResponse from(StorefrontLocation storefrontLocation) {
        var location = storefrontLocation.location();
        return new StorefrontLocationResponse(
            location.id(), location.name(), location.address(), location.city(), location.province(),
            location.latitude(), location.longitude(), location.businessPhoneNumber(),
            location.openingHours().stream()
                .map(hours -> new Hours(hours.day().name(), hours.opensAt(), hours.closesAt()))
                .toList(),
            new Business(location.businessId(), location.businessDisplayName(), location.businessLogoUrl(),
                location.businessCoverImageUrl(), location.businessType().name()),
            location.availability(), location.nextOpensAt(), location.distanceMeters(), location.deliverable(),
            location.canOrder(), location.cannotOrderReason(), Rating.of(storefrontLocation.rating()),
            location.acceptsBookings());
    }
}
