package com.amansi.catalog.interfaces;

import jakarta.validation.constraints.NotBlank;

public record RenameMenuGroupRequest(@NotBlank String name) {
}
