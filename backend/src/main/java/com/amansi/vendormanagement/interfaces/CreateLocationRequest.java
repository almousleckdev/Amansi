package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;

public record CreateLocationRequest(
    @NotBlank String name,
    double latitude,
    double longitude,
    @Positive int deliveryRadiusMeters) {
}
