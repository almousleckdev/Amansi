package com.amansi.platformadmin.application;

import com.amansi.platform.api.AccountLockedException;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.testsupport.LogoFixture;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.Clock;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@Import(InMemoryDocumentStorageConfiguration.class)
class PlatformAdminIntegrationTests extends PostgresIntegrationTest {

    @Autowired
    AdminAuthenticationService authenticationService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleService roleService;

    @Autowired
    CategoryService categoryService;

    @Autowired
    CategoryQueryService categoryQueryService;

    @Autowired
    AdminUserService adminUserService;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    Clock clock;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate adminJdbcTemplate;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private AdminUser createTestAdmin(String username, String rawPassword) {
        var admin = AdminUser.create(username, passwordEncoder.encode(rawPassword), clock.instant());
        adminUserRepository.save(admin);
        return admin;
    }

    @Test
    void loggingInWithTheCorrectPasswordIssuesATokenPairAndFlagsMustChangePassword() {
        createTestAdmin("test-admin-1", "correct-password");

        var result = authenticationService.login("test-admin-1", "correct-password", "127.0.0.1", "junit");

        assertThat(result.mustChangePassword()).isTrue();
        assertThat(result.tokenPair().accessToken()).isNotBlank();
    }

    @Test
    void loggingInWithTheWrongPasswordIsRejectedAndCounted() {
        createTestAdmin("test-admin-2", "correct-password");

        assertThatThrownBy(() -> authenticationService.login("test-admin-2", "wrong-password", null, null))
            .isInstanceOf(InvalidCredentialsException.class);

        var reloaded = adminUserRepository.findByUsername("test-admin-2").orElseThrow();
        assertThat(reloaded.failedLoginAttempts()).isEqualTo(1);
    }

    @Test
    void reachingTheFailedAttemptThresholdLocksTheAccountEvenForACorrectPasswordAfterward() {
        createTestAdmin("test-admin-3", "correct-password");

        for (int i = 0; i < AdminUser.MAX_FAILED_LOGIN_ATTEMPTS; i++) {
            assertThatThrownBy(() -> authenticationService.login("test-admin-3", "wrong-password", null, null))
                .isInstanceOf(InvalidCredentialsException.class);
        }

        assertThatThrownBy(() -> authenticationService.login("test-admin-3", "correct-password", null, null))
            .isInstanceOf(AccountLockedException.class);
    }

    @Test
    void aPermissionCheckedOperationWithNoAdminContextIsDenied() {
        assertThatThrownBy(() -> roleService.createRole("SUPPORT", "Support staff"))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aPermissionCheckedOperationWithoutTheRequiredPermissionIsDenied() {
        var admin = createTestAdmin("test-admin-4", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), java.util.Set.of(Permission.CATEGORY_READ)));

        assertThatThrownBy(() -> roleService.createRole("SUPPORT", "Support staff"))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aPermissionCheckedOperationWithTheRequiredPermissionSucceeds() {
        var admin = createTestAdmin("test-admin-5", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), java.util.Set.of(Permission.ROLE_CREATE)));

        var role = roleService.createRole("SUPPORT", "Support staff");

        assertThat(role.name()).isEqualTo("SUPPORT");
    }

    @Test
    void categoryOperationsArePermissionCheckedAndAuditedEndToEnd() {
        var admin = createTestAdmin("test-admin-6", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(),
            java.util.Set.of(Permission.CATEGORY_CREATE, Permission.CATEGORY_DEPRECATE)));

        var category = categoryService.create(null, "Malian", null, null, null);
        categoryService.deprecate(category.id());

        var auditedActions = adminJdbcTemplate.queryForList(
            "select action from platformadmin.audit_log where resource_id = ? order by occurred_at",
            String.class, category.id().toString());

        assertThat(auditedActions).containsExactly("CATEGORY_CREATED", "CATEGORY_DEPRECATED");
    }

    @Test
    void aCategoryIconMustBeAnImageAndIsKept() {
        var admin = createTestAdmin("test-admin-logo", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(),
            java.util.Set.of(Permission.CATEGORY_CREATE, Permission.CATEGORY_UPDATE, Permission.CATEGORY_READ)));

        assertThatThrownBy(() -> categoryService.create(
                null, "Not an image", null, new MockMultipartFile("icon", "x.txt", "text/plain", new byte[] {1}), null))
            .isInstanceOf(com.amansi.platform.api.DomainException.class);

        var created = categoryService.create(null, "Ivorian", null, LogoFixture.png(), null);
        assertThat(created.iconUrl()).startsWith("in-memory://CATEGORY_ICON/");

        var replaced = categoryService.replaceIcon(created.id(), LogoFixture.png());
        assertThat(replaced.iconUrl()).isNotBlank();
        assertThat(categoryQueryService.listManaged())
            .filteredOn(view -> view.category().id().equals(created.id())).singleElement()
            .satisfies(view -> assertThat(view.category().iconUrl()).isNotBlank());
    }

    @Test
    void listingActiveCategoriesRequiresNoAdminPermissionAndExcludesDeprecatedOnes() {
        var admin = createTestAdmin("test-admin-7", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), java.util.Set.of(Permission.CATEGORY_CREATE, Permission.CATEGORY_DEPRECATE)));
        var visible = categoryService.create(null, "Senegalese", null, null, null);
        var hidden = categoryService.create(null, "Retired Cuisine", null, null, null);
        categoryService.deprecate(hidden.id());
        AdminActorContext.clear();

        var active = categoryQueryService.activeTopLevel();

        assertThat(active).extracting(c -> c.id()).contains(visible.id()).doesNotContain(hidden.id());
    }

    @Test
    void getCurrentAdminReturnsTheAuthenticatedAdminRegardlessOfGrantedPermissions() {
        var admin = createTestAdmin("test-admin-8", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), java.util.Set.of(Permission.CATEGORY_READ)));

        var current = adminUserService.getCurrentAdmin();

        assertThat(current.id()).isEqualTo(admin.id());
        assertThat(current.username()).isEqualTo("test-admin-8");
    }

    @Test
    void getCurrentAdminWithNoAuthenticatedContextIsDenied() {
        assertThatThrownBy(() -> adminUserService.getCurrentAdmin())
            .isInstanceOf(AuthorizationDeniedException.class);
    }
}
