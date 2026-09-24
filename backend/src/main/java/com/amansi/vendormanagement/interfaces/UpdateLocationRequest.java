package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;

public record UpdateLocationRequest(
    @NotBlank String name,
    @NotBlank String address,
    @NotBlank String city,
    @NotBlank String province,
    double latitude,
    double longitude,
    @Positive int deliveryRadiusMeters) {
}
