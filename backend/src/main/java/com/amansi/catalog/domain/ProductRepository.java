package com.amansi.catalog.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ProductRepository {
    Optional<Product> findById(UUID id);
    Optional<Product> findByIdForUpdate(UUID id);
    List<Product> findByBusinessId(TenantId businessId);
    void save(Product product);
}
