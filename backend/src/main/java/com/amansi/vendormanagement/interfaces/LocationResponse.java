package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Location;

import java.time.DayOfWeek;
import java.time.LocalTime;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

public record LocationResponse(
    UUID id,
    String name,
    String address,
    String city,
    String province,
    double latitude,
    double longitude,
    String status,
    int deliveryRadiusMeters,
    int bookingCapacityPerSlot,
    List<DayHours> openingHours) {

    public record DayHours(DayOfWeek dayOfWeek, LocalTime opensAt, LocalTime closesAt) {
    }

    public static LocationResponse from(Location location) {
        return new LocationResponse(
            location.id(),
            location.name(),
            location.address(),
            location.city(),
            location.province(),
            location.geoPoint().latitude(),
            location.geoPoint().longitude(),
            location.status().name(),
            location.deliveryRadiusMeters(),
            location.bookingCapacityPerSlot(),
            location.openingHours().days().stream()
                .sorted(Comparator.comparing(schedule -> schedule.day()))
                .map(schedule -> new DayHours(schedule.day(), schedule.opensAt(), schedule.closesAt()))
                .toList());
    }
}
