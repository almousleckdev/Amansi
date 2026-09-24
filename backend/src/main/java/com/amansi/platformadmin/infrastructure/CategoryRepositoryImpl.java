package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.Category;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.CategoryRepository;
import com.amansi.platformadmin.domain.CategoryStatus;
import com.amansi.sharedkernel.BusinessType;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;
import java.util.Optional;
import java.util.UUID;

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
    public List<Category> findByKind(CategoryKind kind) {
        return jpaRepository.findByKind(kind.name()).stream().map(this::toDomain).toList();
    }

    @Override
    public void save(Category category) {
        var existingOpt = jpaRepository.findById(category.id());
        CategoryJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setName(category.name());
            entity.setDisplayOrder(category.displayOrder());
            entity.setStatus(category.status().name());
            entity.setRecommendedBusinessTypes(names(category));
        } else {
            entity = new CategoryJpaEntity(
                category.id(), category.kind().name(), category.name(), category.displayOrder(),
                category.status().name(), category.createdAt());
            entity.setRecommendedBusinessTypes(names(category));
        }
        jpaRepository.save(entity);
    }

    private Category toDomain(CategoryJpaEntity entity) {
        return Category.reconstitute(
            entity.getId(), CategoryKind.valueOf(entity.getKind()),
                entity.getName(), entity.getDisplayOrder(),
            CategoryStatus.valueOf(entity.getStatus()), entity.getCreatedAt(),
            entity.getRecommendedBusinessTypes().stream().map(BusinessType::valueOf).collect(Collectors.toSet()));
    }

    private Set<String> names(Category category) {
        return category.recommendedBusinessTypes().stream().map(Enum::name).collect(Collectors.toSet());
    }
}
