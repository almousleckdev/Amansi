package com.amansi.vendormanagement.application;

import java.util.List;

public record VendorApplicationLocation(
    String name, String address, String city, String province, double latitude, double longitude,
    int deliveryRadiusMeters, List<VendorApplicationDayHours> openingHours) {
}
