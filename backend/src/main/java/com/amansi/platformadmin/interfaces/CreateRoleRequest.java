package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;

public record CreateRoleRequest(@NotBlank String name, String description) {
}
