package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

record ChangePasswordRequest(
    @NotBlank @Size(min = 8, max = 128)
    String password) {}
