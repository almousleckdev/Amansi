package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.VehicleType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record UpdateVehicleDetailsRequest(
    @NotBlank String nationalIdNumber,
    @NotNull VehicleType vehicleType,
    String vehiclePlateNumber,
    String vehicleColor) {}
