package com.amansi.platformadmin.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.UUID;

interface CategoryJpaRepository extends JpaRepository<CategoryJpaEntity, UUID> {
    boolean existsBySlug(String slug);
}
