package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.VendorStaffRole;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record InviteStaffRequest(
    @NotBlank String phoneNumber,
    @NotBlank @Size(min = 8, max = 128) String password,
    @NotNull VendorStaffRole role,
    @Valid @NotNull LocationScopeRequest locationScope) {
}
