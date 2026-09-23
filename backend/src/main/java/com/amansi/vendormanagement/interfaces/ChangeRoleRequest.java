package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.VendorStaffRole;
import jakarta.validation.constraints.NotNull;

public record ChangeRoleRequest(@NotNull VendorStaffRole role) {
}
