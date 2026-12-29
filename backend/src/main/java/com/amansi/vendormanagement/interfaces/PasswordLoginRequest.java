package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import org.jspecify.annotations.Nullable;

record PasswordLoginRequest(
    @NotBlank
    String phoneNumber,
    @NotBlank
    String password,
    @Nullable LoginDevice device) {}
