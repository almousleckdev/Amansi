package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AdminUserStatus;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.RawPassword;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import org.jspecify.annotations.Nullable;

import java.time.Clock;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;
import java.util.UUID;

@Service
public class AdminUserService {

    private static final String AVATAR_DOCUMENT_TYPE = "ADMIN_AVATAR";
    private static final Set<String> ACCEPTED_IMAGE_TYPES = Set.of("image/jpeg", "image/png", "image/webp");

    private final AdminUserRepository repository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuditLogService auditLogService;
    private final DocumentStorageService storageService;
    private final Clock clock;

    public AdminUserService(
            AdminUserRepository repository, RoleRepository roleRepository, PasswordEncoder passwordEncoder,
            AuditLogService auditLogService, DocumentStorageService storageService, Clock clock) {
        this.repository = repository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
        this.auditLogService = auditLogService;
        this.storageService = storageService;
        this.clock = clock;
    }

    @RequiresPermission(Permission.ADMIN_USER_READ)
    @Transactional(readOnly = true)
    public List<AdminUserSummary> listAdminUsers() {
        var roleNames = roleRepository.findAll().stream().collect(Collectors.toMap(Role::id, Role::name));
        return repository.findAll().stream()
            .map(account -> AdminUserSummary.of(account, roleNames))
            .toList();
    }

    @RequiresPermission(Permission.ADMIN_USER_CREATE)
    @Transactional
    public AdminUser createAdminUser(String username, String rawPassword, Set<UUID> roleIds) {
        var trimmedUsername = username == null ? "" : username.trim();
        if (repository.findByUsername(trimmedUsername).isPresent()) {
            throw new DomainException("an admin user named \"" + trimmedUsername + "\" already exists");
        }
        if (!roleIds.isEmpty()) {
            requireCurrentActorPermission(Permission.ROLE_ASSIGN);
            roleIds.forEach(this::requireRoleExists);
        }
        var password = RawPassword.of(rawPassword);
        var account = AdminUser.create(trimmedUsername, passwordEncoder.encode(password.value()), clock.instant());
        roleIds.forEach(account::assignRole);
        repository.save(account);
        audit("ADMIN_USER_CREATED", account.id());
        return account;
    }

    @RequiresPermission(Permission.ADMIN_USER_RESET_PASSWORD)
    @Transactional
    public void resetPassword(UUID adminUserId, String rawPassword) {
        rejectSelfService(adminUserId, "reset your own password here; change it from your account instead");
        var account = findOrThrow(adminUserId);
        var password = RawPassword.of(rawPassword);
        account.resetPassword(passwordEncoder.encode(password.value()));
        repository.save(account);
        audit("ADMIN_USER_PASSWORD_RESET", adminUserId);
    }

    @RequiresPermission(Permission.ROLE_ASSIGN)
    @Transactional
    public void assignRole(UUID adminUserId, UUID roleId) {
        rejectSelfService(adminUserId, "change your own roles");
        requireRoleExists(roleId);
        var account = findOrThrow(adminUserId);
        account.assignRole(roleId);
        repository.save(account);
        audit("ADMIN_ROLE_CHANGED", adminUserId);
    }

    @RequiresPermission(Permission.ROLE_ASSIGN)
    @Transactional
    public void revokeRole(UUID adminUserId, UUID roleId) {
        rejectSelfService(adminUserId, "change your own roles");
        var account = findOrThrow(adminUserId);
        account.revokeRole(roleId);
        repository.save(account);
        audit("ADMIN_ROLE_CHANGED", adminUserId);
    }

    @RequiresPermission(Permission.ADMIN_USER_SUSPEND)
    @Transactional
    public void suspend(UUID adminUserId) {
        rejectSelfService(adminUserId, "suspend your own account");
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

    @Transactional
    public AdminUser updateOwnProfile(@Nullable String displayName, @Nullable String email, @Nullable String phone) {
        var account = getCurrentAdmin();
        validateContact(email, phone);
        account.updateProfile(displayName, email, phone);
        repository.save(account);
        audit("ADMIN_PROFILE_UPDATED", account.id());
        return account;
    }

    @Transactional
    public AdminUser changeOwnAvatar(MultipartFile image) {
        var account = getCurrentAdmin();
        if (image.isEmpty() || image.getContentType() == null || !ACCEPTED_IMAGE_TYPES.contains(image.getContentType())) {
            throw new DomainException("the profile image must be a JPG, PNG or WebP file");
        }
        account.changeAvatar(storageService.upload(account.id(), AVATAR_DOCUMENT_TYPE, image));
        repository.save(account);
        audit("ADMIN_AVATAR_CHANGED", account.id());
        return account;
    }

    @Transactional
    public void changeOwnPassword(String currentPassword, String newPassword) {
        var account = getCurrentAdmin();
        if (!passwordEncoder.matches(currentPassword, account.passwordHash())) {
            throw new DomainException("the current password is incorrect");
        }
        var password = RawPassword.of(newPassword);
        account.changePassword(passwordEncoder.encode(password.value()));
        repository.save(account);
        audit("ADMIN_PASSWORD_CHANGED", account.id());
    }

    private static void validateContact(@Nullable String email, @Nullable String phone) {
        try {
            if (email != null && !email.isBlank()) {
                Email.of(email.trim());
            }
            if (phone != null && !phone.isBlank()) {
                PhoneNumber.of(phone.trim());
            }
        } catch (IllegalArgumentException e) {
            throw new DomainException(e.getMessage());
        }
    }

    public AdminUser getCurrentAdmin() {
        var actor = AdminActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated admin context"));
        return findOrThrow(actor.adminId());
    }

    private void rejectSelfService(UUID adminUserId, String attempted) {
        boolean isSelf = AdminActorContext.current().map(actor -> actor.adminId().equals(adminUserId)).orElse(false);
        if (isSelf) {
            throw new DomainException("you cannot " + attempted);
        }
    }

    private void requireCurrentActorPermission(Permission permission) {
        boolean allowed = AdminActorContext.current().map(actor -> actor.hasPermission(permission)).orElse(false);
        if (!allowed) {
            throw new AuthorizationDeniedException("missing permission " + permission);
        }
    }

    private void requireRoleExists(UUID roleId) {
        roleRepository.findById(roleId)
            .orElseThrow(() -> new ResourceNotFoundException("role not found: " + roleId));
    }

    public record RoleRef(UUID id, String name) {
    }

    public record AdminUserSummary(
            UUID id, String username, AdminUserStatus status, boolean mustChangePassword,
            @Nullable Instant lockedUntil, Instant createdAt, List<RoleRef> roles) {

        static AdminUserSummary of(AdminUser account, Map<UUID, String> roleNames) {
            var roles = account.roleIds().stream()
                .filter(roleNames::containsKey)
                .map(roleId -> new RoleRef(roleId, roleNames.get(roleId)))
                .sorted(Comparator.comparing(RoleRef::name))
                .toList();
            return new AdminUserSummary(
                account.id(), account.username(), account.status(), account.mustChangePassword(),
                account.lockedUntil(), account.createdAt(), roles);
        }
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
