package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.GeoPoint;

public record PickupLocation(String name, String address, String phoneNumber, GeoPoint point) {
}
