package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.ManagedCategoryView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ManagedCategoryResponse(
    UUID id, @Nullable UUID parentId, String name, String slug, @Nullable String description,
    @Nullable String iconUrl, @Nullable String imageUrl, int displayOrder, String status, Instant createdAt,
    Instant updatedAt, List<String> businessTypes, int depth, int childCount, int directBusinessCount, int totalBusinessCount) {

    public static ManagedCategoryResponse from(ManagedCategoryView view) {
        var category = view.category();
        return new ManagedCategoryResponse(
            category.id(), category.parentId(), category.name(), category.slug().value(), category.description(),
            category.iconUrl(), category.imageUrl(), category.displayOrder(), category.status().name(),
            category.createdAt(), category.updatedAt(), BusinessTypeNames.of(category), view.depth(), view.childCount(), view.directBusinessCount(),
            view.totalBusinessCount());
    }
}
