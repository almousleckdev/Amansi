package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.util.Optional;
import java.util.UUID;

public interface VendorStaffAccountAuthRepository {
    Optional<VendorStaffAccount> findById(UUID id);
    Optional<VendorStaffAccount> findByIdForUpdate(UUID id);
    Optional<VendorStaffAccount> findByPhoneNumber(PhoneNumber phoneNumber);
    void save(VendorStaffAccount account);
}
