package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;

public interface BusinessRepository {
    Optional<Business> findById(TenantId id);
    List<Business> findAll();
    void save(Business business);
}
