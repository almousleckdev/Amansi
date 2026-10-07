package com.amansi.platform.api;

import jakarta.validation.constraints.NotBlank;

record ValidatedRequest(@NotBlank String requiredField) {
}
