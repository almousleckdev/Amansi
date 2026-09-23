package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record InitialPasswordRequest(
    @NotBlank String phoneNumber,
    @NotBlank @Size(min = 8) String password
) {}
