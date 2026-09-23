package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RenameCategoryRequest(@NotBlank String name) {
}
