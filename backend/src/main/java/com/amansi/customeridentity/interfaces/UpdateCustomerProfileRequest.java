package com.amansi.customeridentity.interfaces;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record UpdateCustomerProfileRequest(
    @Nullable @Size(max = 100) String name,
    @Nullable @Email String email) {
}
