package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Permission;
import jakarta.validation.constraints.NotNull;

import java.util.Set;

public record ReplaceRolePermissionsRequest(@NotNull Set<Permission> permissions) {
}
