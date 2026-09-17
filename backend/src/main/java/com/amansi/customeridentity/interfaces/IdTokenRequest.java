package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record IdTokenRequest(
    @NotBlank String idToken
) {
}
