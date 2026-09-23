package com.amansi.platformadmin.application;

import com.amansi.platform.api.AccountLockedException;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.CategoryKind;
import com.amansi.platformadmin.domain.Permission;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class PlatformAdminIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    AdminAuthenticationService authenticationService;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleService roleService;

    @Autowired
    CategoryService categoryService;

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

        var category = categoryService.create(CategoryKind.CUISINE, "Malian", 1);
        categoryService.deprecate(category.id());

        var auditedActions = adminJdbcTemplate.queryForList(
            "select action from platformadmin.audit_log where resource_id = ? order by occurred_at",
            String.class, category.id().toString());

        assertThat(auditedActions).containsExactly("CATEGORY_CREATED", "CATEGORY_DEPRECATED");
    }

    @Test
    void listingActiveCategoriesRequiresNoAdminPermissionAndExcludesDeprecatedOnes() {
        var admin = createTestAdmin("test-admin-7", "correct-password");
        AdminActorContext.set(new ResolvedAdminActor(admin.id(), java.util.Set.of(Permission.CATEGORY_CREATE, Permission.CATEGORY_DEPRECATE)));
        var visible = categoryService.create(CategoryKind.CUISINE, "Senegalese", 2);
        var hidden = categoryService.create(CategoryKind.CUISINE, "Retired Cuisine", 3);
        categoryService.deprecate(hidden.id());
        AdminActorContext.clear();

        var active = categoryService.listActiveByKind(CategoryKind.CUISINE);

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
