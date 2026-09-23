package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.Role;

import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public record RoleResponse(UUID id, String name, String description, Set<String> permissions) {

    public static RoleResponse from(Role role) {
        return new RoleResponse(
            role.id(), role.name(), role.description(),
            role.permissions().stream().map(Enum::name).collect(Collectors.toSet()));
    }
}
