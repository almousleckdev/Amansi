package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.testsupport.PostgresIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.DefaultApplicationArguments;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.TestPropertySource;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@TestPropertySource(properties = {
    "AMANSI_SUPER_ADMIN_USERNAME=test-super-admin",
    "AMANSI_SUPER_ADMIN_PASSWORD=Naddina2026#"
})
class SuperAdminBootstrapRunnerIntegrationTests extends PostgresIntegrationTest {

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
        assertThat(passwordEncoder.matches("Naddina2026#", admin.passwordHash())).isTrue();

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
