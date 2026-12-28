package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;

public record UpdateLocationRequest(
    @NotBlank String name,
    @NotBlank String address,
    @NotBlank String city,
    @NotBlank String province,
    double latitude,
    double longitude) {
}
