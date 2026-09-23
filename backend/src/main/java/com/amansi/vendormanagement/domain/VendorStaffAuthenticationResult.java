package com.amansi.vendormanagement.domain;

public sealed interface VendorStaffAuthenticationResult permits VendorStaffAuthenticated, VendorStaffRegistrationPending {
}
