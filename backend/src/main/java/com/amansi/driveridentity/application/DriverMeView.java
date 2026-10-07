package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.driveridentity.domain.VehicleType;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DriverMeView(
    UUID id,
    String phoneNumber,
    @Nullable String firstName,
    @Nullable String lastName,
    DriverAccountStatus status,
    DriverAvailability availability,
    @Nullable VehicleType vehicleType,
    @Nullable String plateNumber,
    @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl) {
}
