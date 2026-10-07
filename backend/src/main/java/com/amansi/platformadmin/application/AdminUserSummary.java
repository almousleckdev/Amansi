package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserStatus;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record AdminUserSummary(
        UUID id, String username, AdminUserStatus status, boolean mustChangePassword,
        @Nullable Instant lockedUntil, Instant createdAt, List<RoleRef> roles) {

    static AdminUserSummary of(AdminUser account, Map<UUID, String> roleNames) {
        var roles = account.roleIds().stream()
            .filter(roleNames::containsKey)
            .map(roleId -> new RoleRef(roleId, roleNames.get(roleId)))
            .sorted(Comparator.comparing(RoleRef::name))
            .toList();
        return new AdminUserSummary(
            account.id(), account.username(), account.status(), account.mustChangePassword(),
            account.lockedUntil(), account.createdAt(), roles);
    }
}
