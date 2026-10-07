package com.amansi.platformadmin.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ProductCategoryRepository {
    Optional<ProductCategory> findById(UUID id);
    List<ProductCategory> findAll();
    void save(ProductCategory category);
}
