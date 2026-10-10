package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.VehicleType;
import org.jspecify.annotations.Nullable;

public record DriverSelfProfileView(
    DriverAccountStatus status,
    @Nullable String firstName,
    @Nullable String lastName,
    @Nullable String province,
    @Nullable String city,
    @Nullable VehicleType vehicleType,
    @Nullable String plateNumber,
    @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl,
    @Nullable String emergencyName,
    @Nullable String emergencyRelationship,
    @Nullable String emergencyPhone,
    @Nullable String emergencyAddress) {
}
