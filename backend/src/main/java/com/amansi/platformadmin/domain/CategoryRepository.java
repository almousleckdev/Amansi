package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CategoryRepository {
    Optional<Category> findById(UUID id);
    List<Category> findAll();
    boolean slugExists(CategorySlug slug);
    void save(Category category);
    void saveAll(List<Category> categories);
    void delete(UUID id);
}
