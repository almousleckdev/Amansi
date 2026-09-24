package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.context.TestPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;

@Testcontainers
@SpringBootTest
@TestPropertySource(properties = {
    "AMANSI_SUPER_ADMIN_USERNAME=test-super-admin",
    "AMANSI_SUPER_ADMIN_PASSWORD=Amansi2026#"
})
class SuperAdminBootstrapRunnerIntegrationTests {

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
    SuperAdminBootstrapRunner runner;

    @Autowired
    AdminUserRepository adminUserRepository;

    @Autowired
    RoleRepository roleRepository;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Test
    void startupCreatesExactlyOneSuperAdminWithEveryPermission() {
        var admin = adminUserRepository.findByUsername("test-super-admin").orElseThrow();
        assertThat(admin.mustChangePassword()).isTrue();
        assertThat(passwordEncoder.matches("Amansi2026#", admin.passwordHash())).isTrue();

        var role = roleRepository.findById(admin.roleIds().iterator().next()).orElseThrow();
        assertThat(role.permissions()).containsExactlyInAnyOrder(Permission.values());
    }

    @Test
    void runningTheBootstrapAgainIsANoOp() {
        long before = adminUserRepository.count();

        runner.run(new DefaultApplicationArguments());

        assertThat(adminUserRepository.count()).isEqualTo(before);
    }

    @Test
    void runningTheBootstrapAgainRestoresAPermissionMissingFromTheSuperAdminRole() {
        var admin = adminUserRepository.findByUsername("test-super-admin").orElseThrow();
        var role = roleRepository.findById(admin.roleIds().iterator().next()).orElseThrow();
        role.revokePermission(Permission.BUSINESS_REJECT);
        roleRepository.save(role);

        runner.run(new DefaultApplicationArguments());

        var reloaded = roleRepository.findById(role.id()).orElseThrow();
        assertThat(reloaded.permissions()).containsExactlyInAnyOrder(Permission.values());
    }
}
