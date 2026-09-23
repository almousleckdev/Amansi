package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record UpdatePersonalInfoRequest(
    @NotBlank String firstName,
    @NotBlank String lastName,
    @NotBlank String province,
    @NotBlank String city) {}
