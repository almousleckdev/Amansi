package com.amansi.catalog.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

interface MenuGroupJpaRepository extends JpaRepository<MenuGroupJpaEntity, UUID> {
    List<MenuGroupJpaEntity> findByBusinessId(UUID businessId);
}
