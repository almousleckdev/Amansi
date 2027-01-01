package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record PublicLocation(
    UUID id,
    UUID businessId,
    String name,
    String address,
    String city,
    String province,
    double latitude,
    double longitude,
    String businessDisplayName,
    String businessPhoneNumber,
    @Nullable String businessLogoUrl,
    @Nullable String businessCoverImageUrl,
    BusinessType businessType,
    List<DayHours> openingHours,
    boolean acceptsBookings,
    String availability,
    @Nullable Instant nextOpensAt,
    @Nullable Double distanceMeters,
    @Nullable Boolean deliverable,
    boolean canOrder,
    @Nullable String cannotOrderReason,
    @Nullable Instant newSince) {
}
