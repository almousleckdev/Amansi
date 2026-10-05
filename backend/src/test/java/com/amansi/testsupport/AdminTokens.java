package com.amansi.testsupport;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.domain.Role;
import com.amansi.platformadmin.domain.RoleRepository;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.UUID;

public final class AdminTokens {

    private final RoleRepository roles;
    private final AdminUserRepository admins;
    private final PasswordEncoder passwordEncoder;
    private final TokenService tokens;
    private final Clock clock;

    public AdminTokens(
            RoleRepository roles, AdminUserRepository admins, PasswordEncoder passwordEncoder, TokenService tokens,
            Clock clock) {
        this.roles = roles;
        this.admins = admins;
        this.passwordEncoder = passwordEncoder;
        this.tokens = tokens;
        this.clock = clock;
    }

    public String bearerWith(Set<Permission> permissions) {
        var suffix = UUID.randomUUID().toString().substring(0, 8);
        var role = Role.create("TEST-" + suffix, "test role", clock.instant());
        permissions.forEach(role::grantPermission);
        roles.save(role);
        var admin = AdminUser.create("admin-" + suffix, passwordEncoder.encode("Correct-password1"), clock.instant());
        admin.assignRole(role.id());
        admins.save(admin);
        return "Bearer " + tokens.issueAccessToken(
            admin.id(), ActorType.PLATFORM_ADMIN, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }
}
