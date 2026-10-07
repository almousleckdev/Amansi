package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.CategorySuggestionKind;
import com.amansi.platformadmin.domain.CategorySuggestion;
import com.amansi.platformadmin.domain.CategorySuggestionRepository;
import com.amansi.platformadmin.domain.CategorySuggestionStatus;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class CategorySuggestionRepositoryImpl implements CategorySuggestionRepository {

    private final CategorySuggestionJpaRepository jpaRepository;

    CategorySuggestionRepositoryImpl(CategorySuggestionJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<CategorySuggestion> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<CategorySuggestion> findByStatus(CategorySuggestionStatus status) {
        return jpaRepository.findByStatusOrderByCreatedAtAsc(status.name()).stream().map(this::toDomain).toList();
    }

    @Override
    public List<CategorySuggestion> findByBusinessId(UUID businessId) {
        return jpaRepository.findByBusinessIdOrderByCreatedAtDesc(businessId).stream().map(this::toDomain).toList();
    }

    @Override
    public boolean existsByResultingCategoryId(UUID categoryId) {
        return jpaRepository.existsByResultingCategoryId(categoryId);
    }

    @Override
    public void save(CategorySuggestion suggestion) {
        var existing = jpaRepository.findById(suggestion.id());
        if (existing.isPresent()) {
            existing.get().applyReview(
                suggestion.status().name(), suggestion.resultingCategoryId(), suggestion.reviewNote(),
                suggestion.reviewedAt());
            jpaRepository.save(existing.get());
            return;
        }
        jpaRepository.save(new CategorySuggestionJpaEntity(
            suggestion.id(), suggestion.kind().name(), suggestion.suggestedName(), suggestion.businessId(),
            suggestion.status().name(), suggestion.resultingCategoryId(), suggestion.reviewNote(),
            suggestion.createdAt(), suggestion.reviewedAt()));
    }

    private CategorySuggestion toDomain(CategorySuggestionJpaEntity entity) {
        return CategorySuggestion.reconstitute(
            entity.getId(), CategorySuggestionKind.valueOf(entity.getKind()), entity.getSuggestedName(), entity.getBusinessId(),
            CategorySuggestionStatus.valueOf(entity.getStatus()), entity.getResultingCategoryId(),
            entity.getReviewNote(), entity.getCreatedAt(), entity.getReviewedAt());
    }
}
