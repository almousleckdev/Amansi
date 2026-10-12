package com.amansi.referrals.domain;

import com.amansi.platform.api.ConflictException;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ReferralInvitationTests {

    private static final Instant NOW = Instant.parse("2026-10-10T12:00:00Z");
    private static final ReferralSettings SETTINGS = new ReferralSettings(
        Duration.ofDays(15), 5, Duration.ofDays(15), Duration.ofDays(30), 0, "https://naddinaexpress.com/r/");

    private static ReferralInvitation invitation() {
        return ReferralInvitation.create(UUID.randomUUID(), SETTINGS, NOW);
    }

    @Test
    void anInvitationIsValidForFifteenDaysAndTakesFiveFriendsAsConfigured() {
        var invitation = invitation();

        assertThat(invitation.status()).isEqualTo(InvitationStatus.ACTIVE);
        assertThat(invitation.createdAt()).isEqualTo(NOW);
        assertThat(invitation.expiresAt()).isEqualTo(NOW.plus(Duration.ofDays(15)));
        assertThat(invitation.maxReferrals()).isEqualTo(5);
    }

    @Test
    void itIsUsableUntilTheInstantItExpires() {
        var invitation = invitation();

        assertThat(invitation.isUsableAt(NOW.plus(Duration.ofDays(15)).minusSeconds(1))).isTrue();
        assertThat(invitation.isUsableAt(NOW.plus(Duration.ofDays(15)))).isFalse();
        assertThat(invitation.hasExpiredAt(NOW.plus(Duration.ofDays(16)))).isTrue();
    }

    @Test
    void expiringIsOnlyPossibleOnceAndOnlyWhileActive() {
        var invitation = invitation();

        assertThat(invitation.expire()).isTrue();
        assertThat(invitation.status()).isEqualTo(InvitationStatus.EXPIRED);
        assertThat(invitation.expire()).isFalse();
        assertThat(invitation.isUsableAt(NOW)).isFalse();
    }

    @Test
    void anExhaustedInvitationCannotBeUsed() {
        var invitation = invitation();

        invitation.exhaust();

        assertThat(invitation.status()).isEqualTo(InvitationStatus.EXHAUSTED);
        assertThat(invitation.isUsableAt(NOW)).isFalse();
        assertThatThrownBy(invitation::exhaust).isInstanceOf(ConflictException.class);
    }

    @Test
    void anAdminCanRevokeAndTheReasonIsKept() {
        var invitation = invitation();
        var admin = UUID.randomUUID();

        invitation.revoke(admin, "shared on a coupon site", NOW.plusSeconds(5));

        assertThat(invitation.status()).isEqualTo(InvitationStatus.REVOKED);
        assertThat(invitation.revokedBy()).isEqualTo(admin);
        assertThat(invitation.revokedReason()).isEqualTo("shared on a coupon site");
        assertThat(invitation.revokedAt()).isEqualTo(NOW.plusSeconds(5));
        assertThat(invitation.isUsableAt(NOW)).isFalse();
        assertThatThrownBy(() -> invitation.revoke(admin, "again", NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void anExpiredInvitationCannotBeRevoked() {
        var invitation = invitation();
        invitation.expire();

        assertThatThrownBy(() -> invitation.revoke(UUID.randomUUID(), "late", NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void theLinkIsTheBaseAddressAndTheTokenWhateverTheTrailingSlash() {
        assertThat(SETTINGS.linkFor("abc")).isEqualTo("https://naddinaexpress.com/r/abc");
        assertThat(new ReferralSettings(Duration.ofDays(1), 1, Duration.ZERO, Duration.ofDays(1), 0, "https://naddinaexpress.com/r").linkFor("abc"))
            .isEqualTo("https://naddinaexpress.com/r/abc");
    }

    @Test
    void settingsRefuseNonsense() {
        assertThatThrownBy(() -> new ReferralSettings(Duration.ZERO, 5, Duration.ZERO, Duration.ofDays(1), 0, "https://x"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new ReferralSettings(Duration.ofDays(1), 0, Duration.ZERO, Duration.ofDays(1), 0, "https://x"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new ReferralSettings(Duration.ofDays(1), 5, Duration.ofDays(-1), Duration.ofDays(1), 0, "https://x"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new ReferralSettings(Duration.ofDays(1), 5, Duration.ZERO, Duration.ofDays(1), -1, "https://x"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new ReferralSettings(Duration.ofDays(1), 5, Duration.ZERO, Duration.ofDays(1), 0, " "))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
