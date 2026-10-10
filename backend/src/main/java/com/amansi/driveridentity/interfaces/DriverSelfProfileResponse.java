package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverSelfProfileView;
import org.jspecify.annotations.Nullable;

public record DriverSelfProfileResponse(
    String status,
    @Nullable String firstName,
    @Nullable String lastName,
    @Nullable String province,
    @Nullable String city,
    @Nullable String vehicleType,
    @Nullable String plateNumber,
    @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl,
    @Nullable String emergencyName,
    @Nullable String emergencyRelationship,
    @Nullable String emergencyPhone,
    @Nullable String emergencyAddress) {

    static DriverSelfProfileResponse from(DriverSelfProfileView view) {
        return new DriverSelfProfileResponse(
            view.status().name(), view.firstName(), view.lastName(), view.province(), view.city(),
            view.vehicleType() == null ? null : view.vehicleType().name(), view.plateNumber(), view.vehicleColor(),
            view.profilePhotoUrl(), view.emergencyName(), view.emergencyRelationship(), view.emergencyPhone(),
            view.emergencyAddress());
    }
}
