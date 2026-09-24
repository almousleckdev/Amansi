package com.amansi.platformadmin.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.Set;
import java.util.UUID;

public record CreateAdminUserRequest(
    @NotBlank @Size(max = 80) String username, @NotBlank String password, Set<UUID> roleIds) {

    public CreateAdminUserRequest {
        roleIds = roleIds == null ? Set.of() : Set.copyOf(roleIds);
    }
}
