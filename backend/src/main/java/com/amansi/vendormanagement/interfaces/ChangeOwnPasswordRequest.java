package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ChangeOwnPasswordRequest(
    @NotBlank String currentPassword,
    @NotBlank @Size(min = 8, max = 128) String newPassword) {
}
