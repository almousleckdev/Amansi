package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.VendorStaffAccount;

import java.util.UUID;

public record VendorStaffResponse(UUID id, String phoneNumber, String role) {

    public static VendorStaffResponse from(VendorStaffAccount account) {
        return new VendorStaffResponse(account.id(), account.phoneNumber().value(), account.role().name());
    }
}
