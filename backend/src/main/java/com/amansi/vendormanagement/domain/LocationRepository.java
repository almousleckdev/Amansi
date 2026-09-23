package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface LocationRepository {
    Optional<Location> findById(UUID id);
    List<Location> findByBusinessId(TenantId businessId);
    void save(Location location);
}
