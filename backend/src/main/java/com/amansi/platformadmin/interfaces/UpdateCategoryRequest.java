package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Category;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record UpdateCategoryRequest(
    @NotBlank @Size(max = Category.MAX_NAME_LENGTH) String name,
    @Nullable @Size(max = Category.MAX_DESCRIPTION_LENGTH) String description,
    @Nullable UUID parentId) {
}
