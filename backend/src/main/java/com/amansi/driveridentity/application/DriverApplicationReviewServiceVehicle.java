package com.amansi.driveridentity.application;

import org.jspecify.annotations.Nullable;

public record DriverApplicationReviewServiceVehicle(String vehicleType, @Nullable String plateNumber, @Nullable String color) {
}
