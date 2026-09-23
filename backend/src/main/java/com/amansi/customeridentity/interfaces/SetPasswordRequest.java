package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record SetPasswordRequest(
    @NotBlank
    String password
) {
}
