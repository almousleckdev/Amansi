package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import com.amansi.sharedkernel.RawPassword;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Arrays;

@Component
public class SuperAdminBootstrapRunner implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(SuperAdminBootstrapRunner.class);
    private static final String SUPER_ADMIN_ROLE_NAME = "SUPER_ADMIN";

    private final AdminUserRepository adminUserRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;
    private final String bootstrapUsername;
    private final String bootstrapPassword;

    public SuperAdminBootstrapRunner(
            AdminUserRepository adminUserRepository, RoleRepository roleRepository, PasswordEncoder passwordEncoder,
            Clock clock,
            @Value("${AMANSI_SUPER_ADMIN_USERNAME:}") String bootstrapUsername,
            @Value("${AMANSI_SUPER_ADMIN_PASSWORD:}") String bootstrapPassword) {
        this.adminUserRepository = adminUserRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
        this.bootstrapUsername = bootstrapUsername;
        this.bootstrapPassword = bootstrapPassword;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (adminUserRepository.count() > 0) {
            grantMissingPermissionsToSuperAdminRole();
            return;
        }

        if (bootstrapUsername.isBlank() || bootstrapPassword.isBlank()) {
            log.warn("no AdminUser exists and AMANSI_SUPER_ADMIN_USERNAME/AMANSI_SUPER_ADMIN_PASSWORD "
                + "are not set - skipping Super Admin bootstrap");
            return;
        }

        RawPassword validatedPassword;
        try {
            validatedPassword = RawPassword.of(bootstrapPassword);
        } catch (IllegalArgumentException e) {
            log.warn("AMANSI_SUPER_ADMIN_PASSWORD does not meet the minimum password policy - "
                + "skipping Super Admin bootstrap: {}", e.getMessage());
            return;
        }

        var now = clock.instant();
        var role = Role.create(SUPER_ADMIN_ROLE_NAME, "Full platform access, bootstrapped at startup", now);
        for (Permission permission : Permission.values()) {
            role.grantPermission(permission);
        }
        roleRepository.save(role);

        var admin = AdminUser.create(bootstrapUsername, passwordEncoder.encode(validatedPassword.value()), now);
        admin.assignRole(role.id());
        adminUserRepository.save(admin);

        log.info("bootstrapped initial Super Admin user '{}' - password must be changed on first login", bootstrapUsername);
    }

    private void grantMissingPermissionsToSuperAdminRole() {
        roleRepository.findAll().stream()
            .filter(role -> role.name().equals(SUPER_ADMIN_ROLE_NAME))
            .forEach(role -> {
                var missing = Arrays.stream(Permission.values())
                    .filter(permission -> !role.permissions().contains(permission))
                    .toList();
                if (missing.isEmpty()) {
                    return;
                }
                missing.forEach(role::grantPermission);
                roleRepository.save(role);
                log.info("granted {} new permission(s) to the {} role: {}", missing.size(), SUPER_ADMIN_ROLE_NAME, missing);
            });
    }
}
