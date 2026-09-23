package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.AdminUser;

import java.util.Set;
import java.util.UUID;

public record AdminUserResponse(UUID id, String username, String status, boolean mustChangePassword, Set<UUID> roleIds) {

    public static AdminUserResponse from(AdminUser adminUser) {
        return new AdminUserResponse(
            adminUser.id(), adminUser.username(), adminUser.status().name(),
            adminUser.mustChangePassword(), adminUser.roleIds());
    }
}
