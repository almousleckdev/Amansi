package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffRole;

import java.util.UUID;

public record ResolvedVendorStaffActor(UUID staffAccountId, VendorStaffRole role) {

    public boolean can(VendorPermission permission) {
        return role.can(permission);
    }
}
