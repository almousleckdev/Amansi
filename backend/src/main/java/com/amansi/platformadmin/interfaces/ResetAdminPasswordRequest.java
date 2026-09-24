package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;

public record ResetAdminPasswordRequest(@NotBlank String password) {
}
