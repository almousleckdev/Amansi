package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RenameProductCategoryRequest(@NotBlank String name) {
}
