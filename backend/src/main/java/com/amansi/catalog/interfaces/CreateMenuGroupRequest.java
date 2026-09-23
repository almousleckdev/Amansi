package com.amansi.catalog.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PositiveOrZero;

public record CreateMenuGroupRequest(@NotBlank String name, @PositiveOrZero int displayOrder) {
}
