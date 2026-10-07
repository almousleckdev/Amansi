package com.amansi.platformadmin.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

interface ProductCategoryJpaRepository extends JpaRepository<ProductCategoryJpaEntity, UUID> {
}
