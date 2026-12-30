package com.amansi.vendormanagement.domain;

import java.util.EnumSet;
import java.util.Set;

import static com.amansi.vendormanagement.domain.VendorPermission.*;

public enum VendorStaffRole {
    OWNER(EnumSet.allOf(VendorPermission.class)),
    MANAGER(EnumSet.complementOf(EnumSet.of(STAFF_ROLE_ASSIGN))),
    STAFF(EnumSet.of(LOCATION_READ, MENU_READ, MENU_AVAILABILITY, ORDER_READ, ORDER_UPDATE,
        BOOKING_READ, BOOKING_UPDATE, REVIEW_READ, PROMOTION_READ));

    private final Set<VendorPermission> permissions;

    VendorStaffRole(Set<VendorPermission> permissions) {
        this.permissions = Set.copyOf(permissions);
    }

    public Set<VendorPermission> permissions() {
        return permissions;
    }

    public boolean can(VendorPermission permission) {
        return permissions.contains(permission);
    }
}
