package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Category;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record CategoryResponse(
    UUID id, @Nullable UUID parentId, String name, String slug, @Nullable String description,
    @Nullable String iconUrl, @Nullable String imageUrl, int displayOrder, String status, Instant createdAt,
    Instant updatedAt, List<String> businessTypes) {

    public static CategoryResponse from(Category category) {
        return new CategoryResponse(
            category.id(), category.parentId(), category.name(), category.slug().value(), category.description(),
            category.iconUrl(), category.imageUrl(), category.displayOrder(), category.status().name(),
            category.createdAt(), category.updatedAt(), BusinessTypeNames.of(category));
    }
}
