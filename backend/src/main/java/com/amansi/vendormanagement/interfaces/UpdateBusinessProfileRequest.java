package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record UpdateBusinessProfileRequest(
    @NotBlank @Size(max = 120) String displayName,
    @Nullable @Size(max = 1000) String description,
    @NotBlank String businessPhoneNumber,
    @NotBlank @Email String businessEmail) {
}
