package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record UpdateSelfProfileRequest(
    @NotBlank @Size(max = 100) String province,
    @NotBlank @Size(max = 100) String city,
    @Size(max = 50) String vehicleColor,
    @NotBlank @Size(max = 100) String emergencyName,
    @NotBlank @Size(max = 50) String emergencyRelationship,
    @NotBlank @Size(max = 20) String emergencyPhone,
    @Size(max = 300) String emergencyAddress) {
}
