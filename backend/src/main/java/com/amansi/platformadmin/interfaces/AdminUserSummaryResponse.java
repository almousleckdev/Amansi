package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.application.AdminUserService.AdminUserSummary;
import com.amansi.platformadmin.application.AdminUserService.RoleRef;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record AdminUserSummaryResponse(
    UUID id, String username, String status, boolean mustChangePassword, @Nullable Instant lockedUntil,
    Instant createdAt, List<RoleRefResponse> roles) {

    public record RoleRefResponse(UUID id, String name) {

        static RoleRefResponse from(RoleRef role) {
            return new RoleRefResponse(role.id(), role.name());
        }
    }

    public static AdminUserSummaryResponse from(AdminUserSummary summary) {
        return new AdminUserSummaryResponse(
            summary.id(), summary.username(), summary.status().name(), summary.mustChangePassword(),
            summary.lockedUntil(), summary.createdAt(), summary.roles().stream().map(RoleRefResponse::from).toList());
    }
}
