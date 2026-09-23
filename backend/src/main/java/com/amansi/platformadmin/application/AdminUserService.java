package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.RawPassword;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.UUID;

@Service
public class AdminUserService {

    private final AdminUserRepository repository;
    private final PasswordEncoder passwordEncoder;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public AdminUserService(AdminUserRepository repository, PasswordEncoder passwordEncoder, AuditLogService auditLogService, Clock clock) {
        this.repository = repository;
        this.passwordEncoder = passwordEncoder;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @RequiresPermission(Permission.ADMIN_USER_CREATE)
    @Transactional
    public AdminUser createAdminUser(String username, String rawPassword) {
        var password = RawPassword.of(rawPassword);
        var account = AdminUser.create(username, passwordEncoder.encode(password.value()), clock.instant());
        repository.save(account);
        audit("ADMIN_USER_CREATED", account.id());
        return account;
    }

    @RequiresPermission(Permission.ROLE_ASSIGN)
    @Transactional
    public void assignRole(UUID adminUserId, UUID roleId) {
        var account = findOrThrow(adminUserId);
        account.assignRole(roleId);
        repository.save(account);
        audit("ADMIN_ROLE_CHANGED", adminUserId);
    }

    @RequiresPermission(Permission.ROLE_ASSIGN)
    @Transactional
    public void revokeRole(UUID adminUserId, UUID roleId) {
        var account = findOrThrow(adminUserId);
        account.revokeRole(roleId);
        repository.save(account);
        audit("ADMIN_ROLE_CHANGED", adminUserId);
    }

    @RequiresPermission(Permission.ADMIN_USER_SUSPEND)
    @Transactional
    public void suspend(UUID adminUserId) {
        var account = findOrThrow(adminUserId);
        account.suspend();
        repository.save(account);
        audit("ADMIN_USER_SUSPENDED", adminUserId);
    }

    @RequiresPermission(Permission.ADMIN_USER_SUSPEND)
    @Transactional
    public void reactivate(UUID adminUserId) {
        var account = findOrThrow(adminUserId);
        account.reactivate();
        repository.save(account);
        audit("ADMIN_USER_REACTIVATED", adminUserId);
    }

    public AdminUser getCurrentAdmin() {
        var actor = AdminActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated admin context"));
        return findOrThrow(actor.adminId());
    }

    private AdminUser findOrThrow(UUID adminUserId) {
        return repository.findById(adminUserId)
            .orElseThrow(() -> new ResourceNotFoundException("admin user not found: " + adminUserId));
    }

    private void audit(String action, UUID adminUserId) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, "AdminUser", adminUserId.toString(), AuditResult.SUCCESS, null, null, null);
    }
}
