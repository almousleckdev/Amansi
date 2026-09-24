package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.Permission;

import org.jspecify.annotations.Nullable;

import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public record AdminMeResponse(
    UUID id, String username, String status, boolean mustChangePassword, Set<String> permissions,
    @Nullable String displayName, @Nullable String email, @Nullable String phone, @Nullable String avatarUrl) {

    public static AdminMeResponse from(AdminUser adminUser, Set<Permission> permissions) {
        return new AdminMeResponse(
            adminUser.id(), adminUser.username(), adminUser.status().name(), adminUser.mustChangePassword(),
            permissions.stream().map(Enum::name).collect(Collectors.toSet()),
            adminUser.displayName(), adminUser.email(), adminUser.phone(), adminUser.avatarUrl());
    }
}
