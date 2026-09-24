package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AdminUserStatus;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.Instant;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class AdminUserRepositoryImpl implements AdminUserRepository {

    private final JdbcTemplate adminJdbcTemplate;

    AdminUserRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public Optional<AdminUser> findById(UUID id) {
        var rows = adminJdbcTemplate.query(
            "select * from platformadmin.admin_user where id = ?", this::mapRow, id);
        return rows.stream().findFirst().map(row -> toDomain(row, loadRoleIds(row.id())));
    }

    @Override
    public Optional<AdminUser> findByUsername(String username) {
        var rows = adminJdbcTemplate.query(
            "select * from platformadmin.admin_user where username = ?", this::mapRow, username);
        return rows.stream().findFirst().map(row -> toDomain(row, loadRoleIds(row.id())));
    }

    @Override
    public List<AdminUser> findAll() {
        return adminJdbcTemplate.query("select * from platformadmin.admin_user order by created_at", this::mapRow).stream()
            .map(row -> toDomain(row, loadRoleIds(row.id())))
            .toList();
    }

    @Override
    public long count() {
        Long count = adminJdbcTemplate.queryForObject("select count(*) from platformadmin.admin_user", Long.class);
        return count != null ? count : 0;
    }

    @Override
    public void save(AdminUser adminUser) {
        adminJdbcTemplate.update(
            """
            insert into platformadmin.admin_user
                (id, username, password_hash, status, must_change_password, failed_login_attempts, locked_until,
                 display_name, email, phone, avatar_url, created_at)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            on conflict (id) do update set
                password_hash = excluded.password_hash,
                status = excluded.status,
                must_change_password = excluded.must_change_password,
                failed_login_attempts = excluded.failed_login_attempts,
                locked_until = excluded.locked_until,
                display_name = excluded.display_name,
                email = excluded.email,
                phone = excluded.phone,
                avatar_url = excluded.avatar_url
            """,
            ps -> {
                ps.setObject(1, adminUser.id());
                ps.setString(2, adminUser.username());
                ps.setString(3, adminUser.passwordHash());
                ps.setString(4, adminUser.status().name());
                ps.setBoolean(5, adminUser.mustChangePassword());
                ps.setInt(6, adminUser.failedLoginAttempts());
                if (adminUser.lockedUntil() != null) {
                    ps.setTimestamp(7, Timestamp.from(adminUser.lockedUntil()));
                } else {
                    ps.setNull(7, Types.TIMESTAMP);
                }
                ps.setString(8, adminUser.displayName());
                ps.setString(9, adminUser.email());
                ps.setString(10, adminUser.phone());
                ps.setString(11, adminUser.avatarUrl());
                ps.setTimestamp(12, Timestamp.from(adminUser.createdAt()));
            });

        adminJdbcTemplate.update("delete from platformadmin.admin_user_role where admin_user_id = ?", adminUser.id());
        for (UUID roleId : adminUser.roleIds()) {
            adminJdbcTemplate.update(
                "insert into platformadmin.admin_user_role (admin_user_id, role_id) values (?, ?)",
                adminUser.id(), roleId);
        }
    }

    private Set<UUID> loadRoleIds(UUID adminUserId) {
        return new HashSet<>(adminJdbcTemplate.query(
            "select role_id from platformadmin.admin_user_role where admin_user_id = ?",
            (rs, rowNum) -> (UUID) rs.getObject("role_id"), adminUserId));
    }

    private AdminUserRow mapRow(java.sql.ResultSet rs, int rowNum) throws SQLException {
        var lockedUntilTimestamp = rs.getTimestamp("locked_until");
        return new AdminUserRow(
            (UUID) rs.getObject("id"), rs.getString("username"), rs.getString("password_hash"),
            rs.getString("status"), rs.getBoolean("must_change_password"), rs.getInt("failed_login_attempts"),
            lockedUntilTimestamp != null ? lockedUntilTimestamp.toInstant() : null,
            rs.getString("display_name"), rs.getString("email"), rs.getString("phone"), rs.getString("avatar_url"),
            rs.getTimestamp("created_at").toInstant());
    }

    private AdminUser toDomain(AdminUserRow row, Set<UUID> roleIds) {
        return AdminUser.reconstitute(
            row.id(), row.username(), row.passwordHash(), roleIds, AdminUserStatus.valueOf(row.status()),
            row.mustChangePassword(), row.failedLoginAttempts(), row.lockedUntil(), row.displayName(), row.email(),
            row.phone(), row.avatarUrl(), row.createdAt());
    }

    private record AdminUserRow(
        UUID id, String username, String passwordHash, String status, boolean mustChangePassword,
        int failedLoginAttempts, @Nullable Instant lockedUntil, @Nullable String displayName, @Nullable String email,
        @Nullable String phone, @Nullable String avatarUrl, Instant createdAt) {
    }
}
