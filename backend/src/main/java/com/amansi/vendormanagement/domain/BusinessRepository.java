package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface BusinessRepository {
    Optional<Business> findById(TenantId id);
    List<Business> findAll();
    void save(Business business);
    void saveCategories(TenantId businessId, UUID primaryCategoryId, List<UUID> additionalCategoryIds);
    List<UUID> findCategoryIds(TenantId businessId);
}
