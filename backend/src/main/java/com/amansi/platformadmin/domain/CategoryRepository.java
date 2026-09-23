package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CategoryRepository {
    Optional<Category> findById(UUID id);
    List<Category> findByKind(CategoryKind kind);
    void save(Category category);
}
