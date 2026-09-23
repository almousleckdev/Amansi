package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;

record PasswordLoginRequest(
    @NotBlank
    String phoneNumber,
    @NotBlank
    String password) {}
