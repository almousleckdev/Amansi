package com.amansi.catalog.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record ChangeCategoryRequest(@NotNull UUID categoryId) {
}
