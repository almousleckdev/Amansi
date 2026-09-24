package com.amansi.vendormanagement.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

interface VendorStaffAccountJpaRepository extends JpaRepository<VendorStaffAccountJpaEntity, UUID> {
    List<VendorStaffAccountJpaEntity> findByBusinessIdAndRemovedFalse(UUID businessId);
    boolean existsByBusinessIdAndRole(UUID businessId, String role);
}
