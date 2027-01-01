package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.LocationStatus;
import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

record LocationRow(
    UUID id, UUID businessId, String name, String address, String city, String province, double latitude,
    double longitude, LocationStatus status, int bookingCapacityPerSlot,
    String businessDisplayName, String businessPhoneNumber,
    @Nullable String businessLogoUrl, @Nullable String businessCoverImageUrl, BusinessType businessType, BusinessStatus businessStatus,
    @Nullable Double distanceMeters, @Nullable Instant approvedAt) {
}
