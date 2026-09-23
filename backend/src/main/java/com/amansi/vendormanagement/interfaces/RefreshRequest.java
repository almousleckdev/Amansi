package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RefreshRequest(
    @NotBlank String refreshToken) {
}
