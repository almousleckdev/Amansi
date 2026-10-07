package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CategorySuggestionRepository {
    Optional<CategorySuggestion> findById(UUID id);
    List<CategorySuggestion> findByStatus(CategorySuggestionStatus status);
    List<CategorySuggestion> findByBusinessId(UUID businessId);
    boolean existsByResultingCategoryId(UUID categoryId);
    void save(CategorySuggestion suggestion);
}
