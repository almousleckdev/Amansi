package com.amansi.driveridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

record PasswordLoginRequest(
    @NotBlank
    String phoneNumber,
    @NotBlank
    String password) {}
