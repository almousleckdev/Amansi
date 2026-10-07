package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.ProductCategory;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record ProductCategoryResponse(
    UUID id, String name, int displayOrder, String status, @Nullable String logoUrl) {

    public static ProductCategoryResponse from(ProductCategory category) {
        return new ProductCategoryResponse(
            category.id(), category.name(), category.displayOrder(), category.status().name(), category.logoUrl());
    }
}
