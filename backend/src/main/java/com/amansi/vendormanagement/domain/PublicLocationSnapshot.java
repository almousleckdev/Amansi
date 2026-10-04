package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.BusinessType;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record PublicLocationSnapshot(
    UUID id,
    UUID businessId,
    String name,
    String address,
    String city,
    String province,
    LocationStatus status,
    int deliveryRadiusMeters,
    int bookingCapacityPerSlot,
    @Nullable OpeningHours openingHours,
    String businessDisplayName,
    @Nullable String businessLogoUrl,
    @Nullable String businessCoverImageUrl,
    BusinessType businessType,
    BusinessStatus businessStatus,
    @Nullable Double distanceMeters) {
}
