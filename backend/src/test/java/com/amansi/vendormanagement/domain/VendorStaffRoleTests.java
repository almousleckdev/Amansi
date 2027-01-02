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
    void aStaffMemberIsReadOnlyPlusOrdersBookingsAndDishAvailability() {
        assertThat(VendorStaffRole.STAFF.permissions()).containsExactlyInAnyOrder(
            VendorPermission.LOCATION_READ, VendorPermission.MENU_READ, VendorPermission.MENU_AVAILABILITY,
            VendorPermission.ORDER_READ,
            VendorPermission.ORDER_UPDATE, VendorPermission.BOOKING_READ, VendorPermission.BOOKING_UPDATE,
            VendorPermission.REVIEW_READ, VendorPermission.PROMOTION_READ);
    }

    @Test
    void onlyOwnersAndManagersCanAnswerAndReportReviews() {
        assertThat(VendorStaffRole.OWNER.permissions()).contains(VendorPermission.REVIEW_READ, VendorPermission.REVIEW_RESPOND);
        assertThat(VendorStaffRole.MANAGER.permissions()).contains(VendorPermission.REVIEW_READ, VendorPermission.REVIEW_RESPOND);
        assertThat(VendorStaffRole.STAFF.permissions()).doesNotContain(VendorPermission.REVIEW_RESPOND);
    }

    @Test
    void onlyOwnersAndManagersManagePromotions() {
        assertThat(VendorStaffRole.OWNER.permissions()).contains(VendorPermission.PROMOTION_READ, VendorPermission.PROMOTION_MANAGE);
        assertThat(VendorStaffRole.MANAGER.permissions()).contains(VendorPermission.PROMOTION_READ, VendorPermission.PROMOTION_MANAGE);
        assertThat(VendorStaffRole.STAFF.permissions()).doesNotContain(VendorPermission.PROMOTION_MANAGE);
    }

    @Test
    void onlyOwnersAndManagersSeeTheCustomersOfTheRestaurant() {
        assertThat(VendorStaffRole.OWNER.permissions()).contains(VendorPermission.CUSTOMER_READ);
        assertThat(VendorStaffRole.MANAGER.permissions()).contains(VendorPermission.CUSTOMER_READ);
        assertThat(VendorStaffRole.STAFF.permissions()).doesNotContain(VendorPermission.CUSTOMER_READ);
    }

    @Test
    void ownersAndManagersCanHandleBookings() {
        assertThat(VendorStaffRole.OWNER.permissions())
            .contains(VendorPermission.BOOKING_READ, VendorPermission.BOOKING_UPDATE);
        assertThat(VendorStaffRole.MANAGER.permissions())
            .contains(VendorPermission.BOOKING_READ, VendorPermission.BOOKING_UPDATE);
    }
}
