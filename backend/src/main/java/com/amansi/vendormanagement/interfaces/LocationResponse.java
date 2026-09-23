package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Location;

import java.util.UUID;

public record LocationResponse(
    UUID id,
    String name,
    double latitude,
    double longitude,
    String status,
    int deliveryRadiusMeters) {

    public static LocationResponse from(Location location) {
        return new LocationResponse(
            location.id(),
            location.name(),
            location.geoPoint().latitude(),
            location.geoPoint().longitude(),
            location.status().name(),
            location.deliveryRadiusMeters());
    }
}
