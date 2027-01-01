package com.amansi.vendormanagement.domain;

import java.time.Instant;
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
    double latitude,
    double longitude,
    LocationStatus status,
    int bookingCapacityPerSlot,
    @Nullable OpeningHours openingHours,
    String businessDisplayName,
    String businessPhoneNumber,
    @Nullable String businessLogoUrl,
    @Nullable String businessCoverImageUrl,
    BusinessType businessType,
    BusinessStatus businessStatus,
    @Nullable Double distanceMeters,
    @Nullable Instant approvedAt) {
}
