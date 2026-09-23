package com.amansi.vendormanagement.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

interface LocationJpaRepository extends JpaRepository<LocationJpaEntity, UUID> {
    List<LocationJpaEntity> findByBusinessId(UUID businessId);
}
