package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategorySlug;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.sharedkernel.BusinessType;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class CategoryRepositoryImpl implements CategoryRepository {

    private final CategoryJpaRepository jpaRepository;

    CategoryRepositoryImpl(CategoryJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<Category> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<Category> findAll() {
        return jpaRepository.findAll().stream().map(this::toDomain).toList();
    }

    @Override
    public boolean slugExists(CategorySlug slug) {
        return jpaRepository.existsBySlug(slug.value());
    }

    @Override
    public void save(Category category) {
        var entity = jpaRepository.findById(category.id())
            .orElseGet(() -> new CategoryJpaEntity(category.id(), category.slug().value(), category.createdAt()));
        entity.setParentId(category.parentId());
        entity.setName(category.name());
        entity.setDescription(category.description());
        entity.setIconUrl(category.iconUrl());
        entity.setImageUrl(category.imageUrl());
        entity.setDisplayOrder(category.displayOrder());
        entity.setStatus(category.status().name());
        entity.setUpdatedAt(category.updatedAt());
        entity.setBusinessTypes(category.businessTypes().stream().map(Enum::name).collect(Collectors.toSet()));
        jpaRepository.save(entity);
    }

    @Override
    public void saveAll(List<Category> categories) {
        categories.forEach(this::save);
    }

    @Override
    public void delete(UUID id) {
        jpaRepository.deleteById(id);
    }

    private Category toDomain(CategoryJpaEntity entity) {
        return Category.reconstitute(
            entity.getId(), entity.getParentId(), entity.getName(), new CategorySlug(entity.getSlug()),
            entity.getDescription(), entity.getIconUrl(), entity.getImageUrl(), entity.getDisplayOrder(),
            CategoryStatus.valueOf(entity.getStatus()), entity.getCreatedAt(), entity.getUpdatedAt(),
            entity.getBusinessTypes().stream().map(BusinessType::valueOf).collect(Collectors.toSet()));
    }
}
