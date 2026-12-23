package com.amansi.platformadmin.application;

import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.multipart.MultipartFile;

import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class AdminAdministrationIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    AdminUserService adminUserService;

    @Autowired
    RoleService roleService;

    @Autowired
    AuditLogService auditLogService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    Clock clock;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private AdminUser existingAdmin(String username) {
        var admin = AdminUser.create(username, passwordEncoder.encode("Correct-password1"), clock.instant());
        adminUserRepository.save(admin);
        return admin;
    }

    private void actAs(AdminUser admin, Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), Set.of(permissions)));
    }

    private Role newRole(String name) {
        var role = Role.create(name, "test role", clock.instant());
        roleRepository.save(role);
        return role;
    }

    @Test
    void creatingAnAdminUserWithARoleAssignsItAndRequiresAPasswordChange() {
        var actor = existingAdmin("creator-1");
        var role = newRole("SUPPORT-1");
        actAs(actor, Permission.ADMIN_USER_CREATE, Permission.ROLE_ASSIGN, Permission.ADMIN_USER_READ);

        var created = adminUserService.createAdminUser("new-admin-1", "Temporary-pass1", Set.of(role.id()));

        assertThat(created.mustChangePassword()).isTrue();
        assertThat(created.roleIds()).containsExactly(role.id());
        var listed = adminUserService.listAdminUsers().stream()
            .filter(summary -> summary.id().equals(created.id())).findFirst().orElseThrow();
        assertThat(listed.roles()).extracting(RoleRef::name).containsExactly("SUPPORT-1");
    }

    @Test
    void assigningARoleAtCreationNeedsTheRoleAssignPermission() {
        var actor = existingAdmin("creator-2");
        var role = newRole("SUPPORT-2");
        actAs(actor, Permission.ADMIN_USER_CREATE);

        assertThatThrownBy(() -> adminUserService.createAdminUser("new-admin-2", "Temporary-pass1", Set.of(role.id())))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aDuplicateUsernameIsRefused() {
        var actor = existingAdmin("creator-3");
        actAs(actor, Permission.ADMIN_USER_CREATE);

        assertThatThrownBy(() -> adminUserService.createAdminUser("creator-3", "Temporary-pass1", Set.of()))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void resettingAPasswordForcesAChangeAndClearsALock() {
        var actor = existingAdmin("resetter-1");
        var target = existingAdmin("locked-target-1");
        target.recordFailedLogin(clock.instant());
        target.changePassword(passwordEncoder.encode("Chosen-password1"));
        adminUserRepository.save(target);
        actAs(actor, Permission.ADMIN_USER_RESET_PASSWORD);

        adminUserService.resetPassword(target.id(), "Another-temp-pass1");

        var reloaded = adminUserRepository.findById(target.id()).orElseThrow();
        assertThat(reloaded.mustChangePassword()).isTrue();
        assertThat(reloaded.failedLoginAttempts()).isZero();
        assertThat(passwordEncoder.matches("Another-temp-pass1", reloaded.passwordHash())).isTrue();
    }

    @Test
    void anAdminCannotSuspendResetOrReRoleThemselves() {
        var actor = existingAdmin("self-actor-1");
        var role = newRole("SUPPORT-3");
        actAs(actor, Permission.ADMIN_USER_SUSPEND, Permission.ADMIN_USER_RESET_PASSWORD, Permission.ROLE_ASSIGN);

        assertThatThrownBy(() -> adminUserService.suspend(actor.id())).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> adminUserService.resetPassword(actor.id(), "Another-temp-pass1")).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> adminUserService.assignRole(actor.id(), role.id())).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> adminUserService.revokeRole(actor.id(), role.id())).isInstanceOf(DomainException.class);
    }

    @Test
    void anAdminCannotGrantARolePermissionsTheyDoNotHoldThemselves() {
        var actor = existingAdmin("role-editor-ceiling-1");
        var role = newRole("SUPPORT-CEILING-1");
        actAs(actor, Permission.ROLE_UPDATE, Permission.BUSINESS_READ);

        assertThatThrownBy(() -> roleService.grantPermission(role.id(), Permission.PAYOUT_MANAGE))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> roleService.replacePermissions(role.id(), Set.of(Permission.BUSINESS_READ, Permission.PAYOUT_MANAGE)))
            .isInstanceOf(AuthorizationDeniedException.class);

        roleService.grantPermission(role.id(), Permission.BUSINESS_READ);
        assertThat(roleRepository.findById(role.id()).orElseThrow().permissions()).containsExactly(Permission.BUSINESS_READ);
    }

    @Test
    void keepingAPermissionTheAdminLacksAlreadyOnTheRoleIsNotAnEscalation() {
        var actor = existingAdmin("role-editor-ceiling-2");
        var role = newRole("SUPPORT-CEILING-2");
        role.grantPermission(Permission.PAYOUT_MANAGE);
        roleRepository.save(role);
        actAs(actor, Permission.ROLE_UPDATE, Permission.BUSINESS_READ);

        roleService.replacePermissions(role.id(), Set.of(Permission.PAYOUT_MANAGE, Permission.BUSINESS_READ));

        assertThat(roleRepository.findById(role.id()).orElseThrow().permissions())
            .containsExactlyInAnyOrder(Permission.PAYOUT_MANAGE, Permission.BUSINESS_READ);
    }

    @Test
    void replacingARolesPermissionsSwapsTheWholeSetAndIsAudited() {
        var actor = existingAdmin("role-editor-1");
        var role = newRole("SUPPORT-4");
        role.grantPermission(Permission.DRIVER_READ);
        roleRepository.save(role);
        actAs(actor, Permission.ROLE_UPDATE, Permission.AUDIT_LOG_READ, Permission.BUSINESS_READ, Permission.CATEGORY_READ);

        roleService.replacePermissions(role.id(), Set.of(Permission.BUSINESS_READ, Permission.CATEGORY_READ));

        var reloaded = roleRepository.findById(role.id()).orElseThrow();
        assertThat(reloaded.permissions()).containsExactlyInAnyOrder(Permission.BUSINESS_READ, Permission.CATEGORY_READ);
        var page = auditLogService.search(new AuditLogFilter(actor.id(), "ROLE_PERMISSIONS_REPLACED", null, null, null, null), 0, 10);
        assertThat(page.entries()).extracting(view -> view.entry().resourceId()).contains(role.id().toString());
    }

    @Test
    void theSuperAdminRoleCannotHaveItsPermissionsChanged() {
        var actor = existingAdmin("role-editor-2");
        actAs(actor, Permission.ROLE_UPDATE);
        var target = roleRepository.findAll().stream().filter(Role::isSuperAdmin).findFirst().orElseGet(() -> {
            var created = Role.create(Role.SUPER_ADMIN_NAME, "bootstrap", clock.instant());
            roleRepository.save(created);
            return created;
        });

        assertThatThrownBy(() -> roleService.replacePermissions(target.id(), Set.of(Permission.BUSINESS_READ)))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> roleService.revokePermission(target.id(), Permission.BUSINESS_READ))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> roleService.grantPermission(target.id(), Permission.BUSINESS_READ))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void aDuplicateRoleNameIsRefused() {
        var actor = existingAdmin("role-creator-1");
        newRole("SUPPORT-5");
        actAs(actor, Permission.ROLE_CREATE);

        assertThatThrownBy(() -> roleService.createRole("support-5", "duplicate")).isInstanceOf(DomainException.class);
    }

    @Test
    void theAuditLogIsSearchableByActionResultAndPagedNewestFirst() {
        var actor = existingAdmin("auditor-1");
        actAs(actor, Permission.ROLE_CREATE, Permission.AUDIT_LOG_READ);
        roleService.createRole("AUDITED-A", "a");
        roleService.createRole("AUDITED-B", "b");

        var firstPage = auditLogService.search(new AuditLogFilter(actor.id(), "ROLE_CREATED", null, AuditResult.SUCCESS, null, null), 0, 1);
        var secondPage = auditLogService.search(new AuditLogFilter(actor.id(), "ROLE_CREATED", null, AuditResult.SUCCESS, null, null), 1, 1);

        assertThat(firstPage.total()).isEqualTo(2);
        assertThat(firstPage.entries()).hasSize(1);
        assertThat(firstPage.entries().get(0).actorUsername()).isEqualTo("auditor-1");
        assertThat(secondPage.entries()).hasSize(1);
        assertThat(firstPage.entries().get(0).entry().timestamp())
            .isAfterOrEqualTo(secondPage.entries().get(0).entry().timestamp());
    }

    @Test
    void readingTheAuditLogNeedsItsOwnPermission() {
        var actor = existingAdmin("auditor-2");
        actAs(actor, Permission.ROLE_READ);

        assertThatThrownBy(() -> auditLogService.search(new AuditLogFilter(null, null, null, null, null, null), 0, 10))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void anAdminUpdatesOnlyTheirOwnProfileWithoutNeedingAnyPermission() {
        var me = existingAdmin("profile-owner-1");
        var other = existingAdmin("profile-owner-2");
        actAs(me);

        adminUserService.updateOwnProfile("  Aminata Traoré  ", "aminata@amansi.ml", "+22370123456");

        var reloaded = adminUserRepository.findById(me.id()).orElseThrow();
        assertThat(reloaded.displayName()).isEqualTo("Aminata Traoré");
        assertThat(reloaded.email()).isEqualTo("aminata@amansi.ml");
        assertThat(reloaded.phone()).isEqualTo("+22370123456");
        assertThat(adminUserRepository.findById(other.id()).orElseThrow().displayName()).isNull();
    }

    @Test
    void anInvalidEmailOrPhoneIsRefusedAndBlankValuesAreCleared() {
        var me = existingAdmin("profile-owner-3");
        actAs(me);
        adminUserService.updateOwnProfile("Name", "name@amansi.ml", "+22370123456");

        assertThatThrownBy(() -> adminUserService.updateOwnProfile("Name", "not-an-email", null))
            .isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> adminUserService.updateOwnProfile("Name", null, "12345"))
            .isInstanceOf(DomainException.class);

        adminUserService.updateOwnProfile("Name", " ", "");
        var reloaded = adminUserRepository.findById(me.id()).orElseThrow();
        assertThat(reloaded.email()).isNull();
        assertThat(reloaded.phone()).isNull();
    }

    @Test
    void anAdminUploadsAnAvatarImageButNotOtherFileTypes() {
        var me = existingAdmin("profile-owner-4");
        actAs(me);

        var updated = adminUserService.changeOwnAvatar(new MockMultipartFile("image", "me.png", "image/png", new byte[] {1, 2}));

        assertThat(updated.avatarUrl()).isEqualTo("in-memory://ADMIN_AVATAR/" + me.id());
        assertThatThrownBy(() -> adminUserService.changeOwnAvatar(
                new MockMultipartFile("image", "cv.pdf", "application/pdf", new byte[] {1})))
            .isInstanceOf(DomainException.class);
    }

    @Test
    void changingOwnPasswordNeedsTheCurrentPasswordAndClearsTheForcedChangeFlag() {
        var me = existingAdmin("profile-owner-5");
        actAs(me);

        assertThatThrownBy(() -> adminUserService.changeOwnPassword("Wrong-password1", "Brand-new-pass1"))
            .isInstanceOf(DomainException.class);

        adminUserService.changeOwnPassword("Correct-password1", "Brand-new-pass1");

        var reloaded = adminUserRepository.findById(me.id()).orElseThrow();
        assertThat(passwordEncoder.matches("Brand-new-pass1", reloaded.passwordHash())).isTrue();
        assertThat(reloaded.mustChangePassword()).isFalse();
    }

    @TestConfiguration
    static class FakeDocumentStorageConfig {
        @Bean
        @Primary
        DocumentStorageService documentStorageService() {
            return new DocumentStorageService() {
                @Override
                public String upload(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String uploadSensitive(UUID ownerId, String docType, MultipartFile file) {
                    return "in-memory://%s/%s".formatted(docType, ownerId);
                }

                @Override
                public String signedUrlFor(String storedReference, Duration ttl) {
                    return storedReference;
                }
            };
        }
    }
}
