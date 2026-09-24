package com.amansi.platformadmin.domain;

import java.time.Instant;
import java.util.EnumSet;
import java.util.Set;
import java.util.UUID;

public class Role {

    public static final String SUPER_ADMIN_NAME = "SUPER_ADMIN";

    private final UUID id;
    private String name;
    private String description;
    private final Set<Permission> permissions;
    private final Instant createdAt;

    private Role(UUID id, String name, String description, Set<Permission> permissions, Instant createdAt) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.permissions = EnumSet.copyOf(permissions.isEmpty() ? EnumSet.noneOf(Permission.class) : permissions);
        this.createdAt = createdAt;
    }

    public static Role create(String name, String description, Instant now) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("role name must not be blank");
        }
        return new Role(UUID.randomUUID(), name, description, EnumSet.noneOf(Permission.class), now);
    }

    public static Role reconstitute(UUID id, String name, String description, Set<Permission> permissions, Instant createdAt) {
        return new Role(id, name, description, permissions, createdAt);
    }

    public void grantPermission(Permission permission) {
        permissions.add(permission);
    }

    public void revokePermission(Permission permission) {
        permissions.remove(permission);
    }

    public void replacePermissions(Set<Permission> newPermissions) {
        permissions.clear();
        permissions.addAll(newPermissions);
    }

    public boolean isSuperAdmin() {
        return SUPER_ADMIN_NAME.equals(name);
    }

    public boolean hasPermission(Permission permission) {
        return permissions.contains(permission);
    }

    public UUID id() {
        return id;
    }

    public String name() {
        return name;
    }

    public String description() {
        return description;
    }

    public Set<Permission> permissions() {
        return Set.copyOf(permissions);
    }

    public Instant createdAt() {
        return createdAt;
    }
}
