package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface VendorStaffAccountRepository {
    Optional<VendorStaffAccount> findById(UUID id);
    List<VendorStaffAccount> findByBusinessId(TenantId businessId);
    boolean existsOwnerForBusiness(TenantId businessId);
    void save(VendorStaffAccount account);
}
