package com.amansi.platformadmin.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AdminUserTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void creatingAnAdminUserRequiresAPasswordChangeOnFirstLogin() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);

        assertThat(admin.mustChangePassword()).isTrue();
        assertThat(admin.status()).isEqualTo(AdminUserStatus.ACTIVE);
        assertThat(admin.isLocked(NOW)).isFalse();
    }

    @Test
    void reachingTheFailedAttemptThresholdLocksTheAccount() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);

        for (int i = 0; i < AdminUser.MAX_FAILED_LOGIN_ATTEMPTS - 1; i++) {
            admin.recordFailedLogin(NOW);
            assertThat(admin.isLocked(NOW)).isFalse();
        }
        admin.recordFailedLogin(NOW);

        assertThat(admin.isLocked(NOW)).isTrue();
        assertThat(admin.isLocked(NOW.plus(AdminUser.LOCKOUT_DURATION).plusSeconds(1))).isFalse();
    }

    @Test
    void aSuccessfulLoginResetsTheFailedAttemptCounter() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);
        admin.recordFailedLogin(NOW);
        admin.recordFailedLogin(NOW);

        admin.recordSuccessfulLogin();

        assertThat(admin.failedLoginAttempts()).isZero();
        assertThat(admin.isLocked(NOW)).isFalse();
    }

    @Test
    void changingPasswordClearsTheMustChangeFlag() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);

        admin.changePassword("new-hashed-value");

        assertThat(admin.mustChangePassword()).isFalse();
        assertThat(admin.passwordHash()).isEqualTo("new-hashed-value");
    }

    @Test
    void suspendingAnActiveAdminSucceeds() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);

        admin.suspend();

        assertThat(admin.status()).isEqualTo(AdminUserStatus.SUSPENDED);
        assertThat(admin.isActive()).isFalse();
    }

    @Test
    void suspendingAnAlreadySuspendedAdminThrows() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);
        admin.suspend();

        assertThatThrownBy(admin::suspend).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void reactivatingASuspendedAdminSucceeds() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);
        admin.suspend();

        admin.reactivate();

        assertThat(admin.status()).isEqualTo(AdminUserStatus.ACTIVE);
    }

    @Test
    void assigningAndRevokingRolesUpdatesTheSet() {
        var admin = AdminUser.create("almousleck", "hashed-value", NOW);
        var roleId = UUID.randomUUID();

        admin.assignRole(roleId);
        assertThat(admin.roleIds()).containsExactly(roleId);

        admin.revokeRole(roleId);
        assertThat(admin.roleIds()).isEmpty();
    }
}
