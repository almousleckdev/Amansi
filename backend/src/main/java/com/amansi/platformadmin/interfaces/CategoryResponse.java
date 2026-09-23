package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Category;

import java.util.UUID;

public record CategoryResponse(UUID id, String kind, String name, int displayOrder, String status) {

    public static CategoryResponse from(Category category) {
        return new CategoryResponse(category.id(), category.kind().name(), category.name(), category.displayOrder(), category.status().name());
    }
}
