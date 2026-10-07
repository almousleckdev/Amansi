package com.amansi.vendormanagement.domain;

import java.util.UUID;

public record ServiceAreaView(
    UUID locationId,
    UUID businessId,
    String businessName,
    String locationName,
    String city,
    String province,
    String address,
    LocationStatus status,
    int deliveryRadiusMeters) {
}
