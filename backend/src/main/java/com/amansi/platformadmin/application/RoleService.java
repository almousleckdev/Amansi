package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class RoleService {

    private final RoleRepository repository;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public RoleService(RoleRepository repository, AuditLogService auditLogService, Clock clock) {
        this.repository = repository;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @RequiresPermission(Permission.ROLE_CREATE)
    @Transactional
    public Role createRole(String name, String description) {
        boolean nameTaken = repository.findAll().stream().anyMatch(existing -> existing.name().equalsIgnoreCase(name.trim()));
        if (nameTaken) {
            throw new DomainException("a role named \"" + name.trim() + "\" already exists");
        }
        var role = Role.create(name.trim(), description, clock.instant());
        repository.save(role);
        audit("ROLE_CREATED", role.id());
        return role;
    }

    @RequiresPermission(Permission.ROLE_UPDATE)
    @Transactional
    public void grantPermission(UUID roleId, Permission permission) {
        var role = findEditableOrThrow(roleId);
        requireActorHolds(Set.of(permission));
        role.grantPermission(permission);
        repository.save(role);
        audit("ROLE_PERMISSION_GRANTED", roleId);
    }

    @RequiresPermission(Permission.ROLE_UPDATE)
    @Transactional
    public void revokePermission(UUID roleId, Permission permission) {
        var role = findEditableOrThrow(roleId);
        role.revokePermission(permission);
        repository.save(role);
        audit("ROLE_PERMISSION_REVOKED", roleId);
    }

    @RequiresPermission(Permission.ROLE_UPDATE)
    @Transactional
    public void replacePermissions(UUID roleId, Set<Permission> permissions) {
        var role = findEditableOrThrow(roleId);
        requireActorHolds(addedBy(role, permissions));
        role.replacePermissions(permissions);
        repository.save(role);
        audit("ROLE_PERMISSIONS_REPLACED", roleId);
    }

    @RequiresPermission(Permission.ROLE_READ)
    public List<Role> listRoles() {
        return repository.findAll();
    }

    private Set<Permission> addedBy(Role role, Set<Permission> replacement) {
        return replacement.stream()
            .filter(permission -> !role.permissions().contains(permission))
            .collect(Collectors.toUnmodifiableSet());
    }

    private void requireActorHolds(Set<Permission> permissions) {
        var actor = AdminActorContext.current().orElseThrow(() -> new AuthorizationDeniedException("not authenticated"));
        var missing = permissions.stream().filter(permission -> !actor.hasPermission(permission)).toList();
        if (!missing.isEmpty()) {
            throw new AuthorizationDeniedException("you cannot grant permissions you do not hold yourself");
        }
    }

    private Role findEditableOrThrow(UUID roleId) {
        var role = findOrThrow(roleId);
        if (role.isSuperAdmin()) {
            throw new DomainException("the permissions of the " + Role.SUPER_ADMIN_NAME + " role cannot be changed");
        }
        return role;
    }

    private Role findOrThrow(UUID roleId) {
        return repository.findById(roleId)
            .orElseThrow(() -> new ResourceNotFoundException("role not found: " + roleId));
    }

    private void audit(String action, UUID roleId) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, "Role", roleId.toString(), AuditResult.SUCCESS, null, null, null);
    }
}
