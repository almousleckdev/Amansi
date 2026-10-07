package com.amansi.platformadmin.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.UUID;

interface CategorySuggestionJpaRepository extends JpaRepository<CategorySuggestionJpaEntity, UUID> {
    List<CategorySuggestionJpaEntity> findByStatusOrderByCreatedAtAsc(String status);
    List<CategorySuggestionJpaEntity> findByBusinessIdOrderByCreatedAtDesc(UUID businessId);
    boolean existsByResultingCategoryId(UUID resultingCategoryId);
}
