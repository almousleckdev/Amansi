package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Category;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record PublicCategoryResponse(
    UUID id, @Nullable UUID parentId, String name, String slug, @Nullable String description,
    @Nullable String iconUrl, @Nullable String imageUrl,
    List<String> businessTypes) {

    public static PublicCategoryResponse from(Category category) {
        return new PublicCategoryResponse(
            category.id(), category.parentId(), category.name(), category.slug().value(), category.description(),
            category.iconUrl(), category.imageUrl(), BusinessTypeNames.of(category));
    }
}
