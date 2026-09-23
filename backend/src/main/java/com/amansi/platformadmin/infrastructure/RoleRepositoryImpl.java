package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.EnumSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Repository
class RoleRepositoryImpl implements RoleRepository {

    private final JdbcTemplate adminJdbcTemplate;

    RoleRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public Optional<Role> findById(UUID id) {
        var rows = adminJdbcTemplate.query(
            "select * from platformadmin.role where id = ?", this::mapRow, id);
        return rows.stream().findFirst().map(row -> toDomain(row, loadPermissions(row.id())));
    }

    @Override
    public List<Role> findAll() {
        return adminJdbcTemplate.query("select * from platformadmin.role", this::mapRow).stream()
            .map(row -> toDomain(row, loadPermissions(row.id())))
            .toList();
    }

    @Override
    public void save(Role role) {
        adminJdbcTemplate.update(
            """
            insert into platformadmin.role (id, name, description, created_at)
            values (?, ?, ?, ?)
            on conflict (id) do update set description = excluded.description
            """,
            role.id(), role.name(), role.description(), Timestamp.from(role.createdAt()));

        adminJdbcTemplate.update("delete from platformadmin.role_permission where role_id = ?", role.id());
        for (Permission permission : role.permissions()) {
            adminJdbcTemplate.update(
                "insert into platformadmin.role_permission (role_id, permission) values (?, ?)",
                role.id(), permission.name());
        }
    }

    private Set<Permission> loadPermissions(UUID roleId) {
        return adminJdbcTemplate.query(
                "select permission from platformadmin.role_permission where role_id = ?",
                (rs, rowNum) -> Permission.valueOf(rs.getString("permission")), roleId)
            .stream()
            .collect(Collectors.toCollection(() -> EnumSet.noneOf(Permission.class)));
    }

    private RoleRow mapRow(java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        return new RoleRow(
            (UUID) rs.getObject("id"), rs.getString("name"), rs.getString("description"),
            rs.getTimestamp("created_at").toInstant());
    }

    private Role toDomain(RoleRow row, Set<Permission> permissions) {
        return Role.reconstitute(row.id(), row.name(), row.description(), permissions, row.createdAt());
    }

    private record RoleRow(UUID id, String name, String description, Instant createdAt) {
    }
}
