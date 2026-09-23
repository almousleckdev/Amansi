package com.amansi.platformadmin.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class RoleTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");

    @Test
    void creatingARoleStartsWithNoPermissions() {
        var role = Role.create("SUPPORT", "Customer support staff", NOW);

        assertThat(role.permissions()).isEmpty();
    }

    @Test
    void creatingARoleWithABlankNameThrows() {
        assertThatThrownBy(() -> Role.create(" ", "description", NOW)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void grantingAPermissionMakesItPresent() {
        var role = Role.create("SUPPORT", "Customer support staff", NOW);

        role.grantPermission(Permission.DRIVER_READ);

        assertThat(role.hasPermission(Permission.DRIVER_READ)).isTrue();
        assertThat(role.hasPermission(Permission.DRIVER_SUSPEND)).isFalse();
    }

    @Test
    void revokingAPermissionRemovesIt() {
        var role = Role.create("SUPPORT", "Customer support staff", NOW);
        role.grantPermission(Permission.DRIVER_READ);

        role.revokePermission(Permission.DRIVER_READ);

        assertThat(role.hasPermission(Permission.DRIVER_READ)).isFalse();
    }

    @Test
    void grantingTheSamePermissionTwiceIsIdempotent() {
        var role = Role.create("SUPPORT", "Customer support staff", NOW);

        role.grantPermission(Permission.DRIVER_READ);
        role.grantPermission(Permission.DRIVER_READ);

        assertThat(role.permissions()).containsExactly(Permission.DRIVER_READ);
    }
}
