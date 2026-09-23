package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public record DriverVehicleDetails(VehicleType vehicleType, @Nullable String plateNumber, @Nullable String color) {

    public DriverVehicleDetails {
        if (vehicleType == null) {
            throw new IllegalArgumentException("vehicle type must not be null");
        }
    }

    public boolean requiresRegistration() {
        return vehicleType != VehicleType.BICYCLE;
    }
}
