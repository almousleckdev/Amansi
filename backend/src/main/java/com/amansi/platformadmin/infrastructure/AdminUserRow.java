package com.amansi.platformadmin.infrastructure;

import java.time.Instant;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

record AdminUserRow(
    UUID id, String username, String passwordHash, String status, boolean mustChangePassword,
    int failedLoginAttempts, @Nullable Instant lockedUntil, @Nullable String displayName, @Nullable String email,
    @Nullable String phone, @Nullable String avatarUrl, Instant createdAt) {
}
