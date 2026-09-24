package com.amansi.platformadmin.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;

public class AdminUser {

    public static final int MAX_FAILED_LOGIN_ATTEMPTS = 5;
    public static final Duration LOCKOUT_DURATION = Duration.ofMinutes(15);

    private final UUID id;
    private final String username;
    private String passwordHash;
    private final Set<UUID> roleIds;
    private AdminUserStatus status;
    private boolean mustChangePassword;
    private int failedLoginAttempts;
    private @Nullable Instant lockedUntil;
    private @Nullable String displayName;
    private @Nullable String email;
    private @Nullable String phone;
    private @Nullable String avatarUrl;
    private final Instant createdAt;

    private AdminUser(
            UUID id, String username, String passwordHash, Set<UUID> roleIds, AdminUserStatus status,
            boolean mustChangePassword, int failedLoginAttempts, @Nullable Instant lockedUntil,
            @Nullable String displayName, @Nullable String email, @Nullable String phone, @Nullable String avatarUrl,
            Instant createdAt) {
        this.id = id;
        this.username = username;
        this.passwordHash = passwordHash;
        this.roleIds = new HashSet<>(roleIds);
        this.status = status;
        this.mustChangePassword = mustChangePassword;
        this.failedLoginAttempts = failedLoginAttempts;
        this.lockedUntil = lockedUntil;
        this.displayName = displayName;
        this.email = email;
        this.phone = phone;
        this.avatarUrl = avatarUrl;
        this.createdAt = createdAt;
    }

    public static AdminUser create(String username, String passwordHash, Instant now) {
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("username must not be blank");
        }
        return new AdminUser(UUID.randomUUID(), username, passwordHash, Set.of(), AdminUserStatus.ACTIVE, true, 0, null,
            null, null, null, null, now);
    }

    public static AdminUser reconstitute(
            UUID id, String username, String passwordHash, Set<UUID> roleIds, AdminUserStatus status,
            boolean mustChangePassword, int failedLoginAttempts, @Nullable Instant lockedUntil,
            @Nullable String displayName, @Nullable String email, @Nullable String phone, @Nullable String avatarUrl,
            Instant createdAt) {
        return new AdminUser(id, username, passwordHash, roleIds, status, mustChangePassword, failedLoginAttempts,
            lockedUntil, displayName, email, phone, avatarUrl, createdAt);
    }

    public void recordFailedLogin(Instant now) {
        failedLoginAttempts++;
        if (failedLoginAttempts >= MAX_FAILED_LOGIN_ATTEMPTS) {
            lockedUntil = now.plus(LOCKOUT_DURATION);
        }
    }

    public void recordSuccessfulLogin() {
        failedLoginAttempts = 0;
        lockedUntil = null;
    }

    public boolean isLocked(Instant now) {
        return lockedUntil != null && now.isBefore(lockedUntil);
    }

    public void suspend() {
        if (status != AdminUserStatus.ACTIVE) {
            throw new IllegalStateException("cannot suspend an admin user with status " + status);
        }
        status = AdminUserStatus.SUSPENDED;
    }

    public void reactivate() {
        if (status != AdminUserStatus.SUSPENDED) {
            throw new IllegalStateException("cannot reactivate an admin user with status " + status);
        }
        status = AdminUserStatus.ACTIVE;
    }

    public boolean isActive() {
        return status == AdminUserStatus.ACTIVE;
    }

    public void changePassword(String newPasswordHash) {
        this.passwordHash = newPasswordHash;
        this.mustChangePassword = false;
    }

    public void resetPassword(String newPasswordHash) {
        this.passwordHash = newPasswordHash;
        this.mustChangePassword = true;
        this.failedLoginAttempts = 0;
        this.lockedUntil = null;
    }

    public void updateProfile(@Nullable String newDisplayName, @Nullable String newEmail, @Nullable String newPhone) {
        this.displayName = blankToNull(newDisplayName);
        this.email = blankToNull(newEmail);
        this.phone = blankToNull(newPhone);
    }

    public void changeAvatar(String newAvatarUrl) {
        this.avatarUrl = newAvatarUrl;
    }

    private static @Nullable String blankToNull(@Nullable String value) {
        return value == null || value.isBlank() ? null : value.trim();
    }

    public void assignRole(UUID roleId) {
        roleIds.add(roleId);
    }

    public void revokeRole(UUID roleId) {
        roleIds.remove(roleId);
    }

    public UUID id() {
        return id;
    }

    public String username() {
        return username;
    }

    public String passwordHash() {
        return passwordHash;
    }

    public Set<UUID> roleIds() {
        return Set.copyOf(roleIds);
    }

    public AdminUserStatus status() {
        return status;
    }

    public boolean mustChangePassword() {
        return mustChangePassword;
    }

    public int failedLoginAttempts() {
        return failedLoginAttempts;
    }

    public @Nullable Instant lockedUntil() {
        return lockedUntil;
    }

    public @Nullable String displayName() {
        return displayName;
    }

    public @Nullable String email() {
        return email;
    }

    public @Nullable String phone() {
        return phone;
    }

    public @Nullable String avatarUrl() {
        return avatarUrl;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
