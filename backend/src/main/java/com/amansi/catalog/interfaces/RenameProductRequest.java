package com.amansi.catalog.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RenameProductRequest(@NotBlank String name) {
}
