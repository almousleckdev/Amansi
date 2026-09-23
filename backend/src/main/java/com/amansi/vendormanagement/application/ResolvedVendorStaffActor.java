package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.VendorStaffRole;

import java.util.UUID;

public record ResolvedVendorStaffActor(UUID staffAccountId, VendorStaffRole role) {

    public boolean hasRole(VendorStaffRole... allowed) {
        for (var candidate : allowed) {
            if (role == candidate) {
                return true;
            }
        }
        return false;
    }
}
