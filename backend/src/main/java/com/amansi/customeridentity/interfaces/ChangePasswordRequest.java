package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.NotBlank;

public record ChangePasswordRequest(
    @NotBlank
    String currentPassword,
    @NotBlank
    String newPassword
) {
}
