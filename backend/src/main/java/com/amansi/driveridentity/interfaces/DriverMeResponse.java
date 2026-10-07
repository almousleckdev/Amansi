package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverMeView;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DriverMeResponse(
    UUID id,
    String phoneNumber,
    @Nullable String firstName,
    @Nullable String lastName,
    String status,
    String availability,
    @Nullable String vehicleType,
    @Nullable String plateNumber,
    @Nullable String vehicleColor,
    @Nullable String profilePhotoUrl) {

    static DriverMeResponse from(DriverMeView view) {
        return new DriverMeResponse(
            view.id(), view.phoneNumber(), view.firstName(), view.lastName(), view.status().name(),
            view.availability().name(), view.vehicleType() == null ? null : view.vehicleType().name(),
            view.plateNumber(), view.vehicleColor(), view.profilePhotoUrl());
    }
}
