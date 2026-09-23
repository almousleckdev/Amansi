package com.amansi.catalog.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface MenuGroupRepository {
    Optional<MenuGroup> findById(UUID id);
    List<MenuGroup> findByBusinessId(TenantId businessId);
    void save(MenuGroup menuGroup);
}
