package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffRole;

import java.util.Set;
import java.util.UUID;

public record ResolvedVendorStaffActor(UUID staffAccountId, VendorStaffRole role, Set<VendorPermission> granted) {

    public ResolvedVendorStaffActor {
        granted = Set.copyOf(granted);
    }

    public ResolvedVendorStaffActor(UUID staffAccountId, VendorStaffRole role) {
        this(staffAccountId, role, Set.of());
    }

    public boolean can(VendorPermission permission) {
        return role.can(permission) || granted.contains(permission);
    }
}
