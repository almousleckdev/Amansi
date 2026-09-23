package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.util.Optional;
import java.util.UUID;

/**
 * Backs the phone-registration/authentication flow, before a {@link VendorStaffAccount} is
 * linked to a {@link Business}. Unlike {@link VendorStaffAccountRepository}, this is never
 * tenant-scoped — an unlinked account has no tenant to scope to.
 */
public interface VendorStaffAccountAuthRepository {
    Optional<VendorStaffAccount> findById(UUID id);
    Optional<VendorStaffAccount> findByPhoneNumber(PhoneNumber phoneNumber);
    void save(VendorStaffAccount account);
}
