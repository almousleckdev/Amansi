package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.VehicleType;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DriverCard(
    UUID driverId, String firstName, String lastName, String phoneNumber,
    @Nullable VehicleType vehicleType, @Nullable String plateNumber, @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl) {

    public String fullName() {
        return firstName + " " + lastName;
    }
}
