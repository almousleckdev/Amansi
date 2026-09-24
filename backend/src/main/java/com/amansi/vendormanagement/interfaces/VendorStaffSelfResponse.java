package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.VendorStaffAccount;

import java.util.UUID;

public record VendorStaffSelfResponse(
    UUID staffAccountId,
    String phoneNumber,
    String role,
    UUID businessId,
    String businessDisplayName,
    String businessStatus) {

    public static VendorStaffSelfResponse from(VendorStaffAccount account, Business business) {
        return new VendorStaffSelfResponse(
            account.id(), account.phoneNumber().value(), account.role().name(),
            business.id().value(), business.displayName(), business.status().name());
    }
}
