package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;

public record CreateAdminUserRequest(@NotBlank String username, @NotBlank String password) {
}
