package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

record SetPasswordRequest(
    @NotBlank @Size(min = 8, max = 128)
    String password) {}
