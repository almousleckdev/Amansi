package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record UpdateEmergencyContactRequest(
    @NotBlank
    String name,
    @NotBlank
    String relationship,
    @NotBlank
    String phone,
    String address) {}
