package com.amansi.vendormanagement.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class VendorStaffRoleTests {

    @Test
    void anOwnerHasEveryPermission() {
        assertThat(VendorStaffRole.OWNER.permissions()).containsExactlyInAnyOrder(VendorPermission.values());
    }

    @Test
    void aManagerHasEverythingExceptAssigningRoles() {
        assertThat(VendorStaffRole.MANAGER.permissions())
            .contains(VendorPermission.MENU_UPDATE, VendorPermission.LOCATION_MANAGE, VendorPermission.STAFF_MANAGE,
                VendorPermission.PROFILE_UPDATE, VendorPermission.FINANCE_READ)
            .doesNotContain(VendorPermission.STAFF_ROLE_ASSIGN);
    }

    @Test
    void aStaffMemberIsReadOnlyPlusOrderHandling() {
        assertThat(VendorStaffRole.STAFF.permissions()).containsExactlyInAnyOrder(
            VendorPermission.LOCATION_READ, VendorPermission.MENU_READ, VendorPermission.ORDER_READ,
            VendorPermission.ORDER_UPDATE);
    }
}
