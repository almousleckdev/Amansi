package com.amansi.vendormanagement.interfaces;

import com.amansi.platformadmin.domain.CategorySuggestionKind;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record CreateCategoryRequestRequest(@NotNull CategorySuggestionKind kind, @NotBlank @Size(max = 80) String name) {
}
