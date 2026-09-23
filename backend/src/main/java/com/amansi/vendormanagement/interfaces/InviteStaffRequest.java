package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.VendorStaffRole;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record InviteStaffRequest(
    @NotBlank String phoneNumber,
    @NotNull VendorStaffRole role,
    @Valid @NotNull LocationScopeRequest locationScope) {
}
