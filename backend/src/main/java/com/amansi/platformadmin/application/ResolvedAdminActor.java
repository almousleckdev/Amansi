package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.Permission;

import java.util.Set;
import java.util.UUID;

public record ResolvedAdminActor(UUID adminId, Set<Permission> permissions) {

    public boolean hasPermission(Permission permission) {
        return permissions.contains(permission);
    }
}
