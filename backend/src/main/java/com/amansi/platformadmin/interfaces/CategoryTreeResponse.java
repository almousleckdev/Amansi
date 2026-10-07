package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.CategoryTreeNode;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record CategoryTreeResponse(
    UUID id, String name, String slug, @Nullable String description, @Nullable String iconUrl,
    @Nullable String imageUrl, List<String> businessTypes,
    List<CategoryTreeResponse> children) {

    public static CategoryTreeResponse from(CategoryTreeNode node) {
        var category = node.category();
        return new CategoryTreeResponse(
            category.id(), category.name(), category.slug().value(), category.description(), category.iconUrl(),
            category.imageUrl(), BusinessTypeNames.of(category),
            node.children().stream().map(CategoryTreeResponse::from).toList());
    }
}
