package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.CategoryKind;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record CreateCategoryRequest(@NotNull CategoryKind kind, @NotBlank String name, int displayOrder) {
}
