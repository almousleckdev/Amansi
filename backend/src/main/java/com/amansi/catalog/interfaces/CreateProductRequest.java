package com.amansi.catalog.interfaces;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CreateProductRequest(
    @NotNull UUID categoryId,
    @NotBlank String name,
    @Nullable String description,
    @Valid @NotNull MoneyRequest basePrice,
    @Nullable String imageUrl) {
}
