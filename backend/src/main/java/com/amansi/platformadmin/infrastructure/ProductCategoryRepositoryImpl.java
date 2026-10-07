package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.platformadmin.domain.ProductCategory;
import com.amansi.platformadmin.domain.ProductCategoryRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class ProductCategoryRepositoryImpl implements ProductCategoryRepository {

    private final ProductCategoryJpaRepository jpaRepository;

    ProductCategoryRepositoryImpl(ProductCategoryJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<ProductCategory> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<ProductCategory> findAll() {
        return jpaRepository.findAll().stream().map(this::toDomain).toList();
    }

    @Override
    public void save(ProductCategory category) {
        var entity = jpaRepository.findById(category.id())
            .orElseGet(() -> new ProductCategoryJpaEntity(category.id(), category.createdAt()));
        entity.setName(category.name());
        entity.setDisplayOrder(category.displayOrder());
        entity.setStatus(category.status().name());
        entity.setLogoUrl(category.logoUrl());
        jpaRepository.save(entity);
    }

    private ProductCategory toDomain(ProductCategoryJpaEntity entity) {
        return ProductCategory.reconstitute(
            entity.getId(), entity.getName(), entity.getDisplayOrder(), CategoryStatus.valueOf(entity.getStatus()),
            entity.getCreatedAt(), entity.getLogoUrl());
    }
}
