package com.amansi.referrals.domain;

import com.amansi.platform.api.ConflictException;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ReferralTests {

    private static final Instant NOW = Instant.parse("2026-10-10T12:00:00Z");
    private static final ReferralSettings SETTINGS = new ReferralSettings(
        Duration.ofDays(15), 5, Duration.ofDays(15), Duration.ofDays(30), 0, "https://naddinaexpress.com/r");
    private static final UUID INVITER = UUID.randomUUID();

    private static Referral referral() {
        var invitation = ReferralInvitation.create(INVITER, SETTINGS, NOW);
        return Referral.attach(invitation, UUID.randomUUID(), NOW);
    }

    @Test
    void aNewReferralWaitsForTheFirstOrder() {
        var referral = referral();

        assertThat(referral.status()).isEqualTo(ReferralStatus.PENDING);
        assertThat(referral.qualifyingOrderId()).isNull();
        assertThat(referral.attachedAt()).isEqualTo(NOW);
    }

    @Test
    void nobodyCanBeReferredByThemselves() {
        var invitation = ReferralInvitation.create(INVITER, SETTINGS, NOW);

        assertThatThrownBy(() -> Referral.attach(invitation, INVITER, NOW)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aPaidOrderMovesItToRegisteredAndCancellingItMovesBack() {
        var referral = referral();

        assertThat(referral.markOrderInProgress(NOW.plusSeconds(60))).isTrue();
        assertThat(referral.status()).isEqualTo(ReferralStatus.REGISTERED);
        assertThat(referral.markOrderInProgress(NOW.plusSeconds(120))).isFalse();
        assertThat(referral.markNoOrderInProgress(NOW.plusSeconds(180))).isTrue();
        assertThat(referral.status()).isEqualTo(ReferralStatus.PENDING);
        assertThat(referral.markNoOrderInProgress(NOW.plusSeconds(240))).isFalse();
    }

    @Test
    void theFullPathIsPendingRegisteredQualifiedRewarded() {
        var referral = referral();
        var order = UUID.randomUUID();

        referral.markOrderInProgress(NOW.plusSeconds(1));
        referral.qualify(order, NOW.plusSeconds(2));
        assertThat(referral.status()).isEqualTo(ReferralStatus.QUALIFIED);
        assertThat(referral.qualifyingOrderId()).isEqualTo(order);
        assertThat(referral.qualifiedAt()).isEqualTo(NOW.plusSeconds(2));

        referral.reward(NOW.plusSeconds(3));
        assertThat(referral.status()).isEqualTo(ReferralStatus.REWARDED);
        assertThat(referral.rewardedAt()).isEqualTo(NOW.plusSeconds(3));
    }

    @Test
    void aReferralCanQualifyStraightFromPendingWhenTheOrderWasPaidAndDeliveredBetweenChecks() {
        var referral = referral();

        referral.qualify(UUID.randomUUID(), NOW.plusSeconds(1));

        assertThat(referral.status()).isEqualTo(ReferralStatus.QUALIFIED);
    }

    @Test
    void aRewardNeedsAQualificationFirst() {
        var referral = referral();

        assertThatThrownBy(() -> referral.reward(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aRewardedReferralCannotQualifyAgainBeRejectedOrExpire() {
        var referral = referral();
        referral.qualify(UUID.randomUUID(), NOW);
        referral.reward(NOW);

        assertThatThrownBy(() -> referral.qualify(UUID.randomUUID(), NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> referral.reject("abuse", NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> referral.expire(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> referral.markOrderInProgress(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aRejectedOrExpiredReferralIsFinal() {
        var rejected = referral();
        rejected.reject("two accounts, one person", NOW);
        assertThat(rejected.status()).isEqualTo(ReferralStatus.REJECTED);
        assertThat(rejected.rejectionReason()).isEqualTo("two accounts, one person");
        assertThatThrownBy(() -> rejected.qualify(UUID.randomUUID(), NOW)).isInstanceOf(ConflictException.class);

        var expired = referral();
        expired.expire(NOW);
        assertThat(expired.status()).isEqualTo(ReferralStatus.EXPIRED);
        assertThatThrownBy(() -> expired.qualify(UUID.randomUUID(), NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void onlyOpenReferralsCanBeRejectedAndOnlyUnqualifiedOnesCanExpire() {
        var qualified = referral();
        qualified.qualify(UUID.randomUUID(), NOW);

        qualified.reject("fraud", NOW);
        assertThat(qualified.status()).isEqualTo(ReferralStatus.REJECTED);

        var alsoQualified = referral();
        alsoQualified.qualify(UUID.randomUUID(), NOW);
        assertThatThrownBy(() -> alsoQualified.expire(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void theQualificationWindowStartsWhenTheFriendJoined() {
        var referral = referral();

        assertThat(referral.qualificationWindowEndedAt(NOW.plus(Duration.ofDays(29)), SETTINGS)).isFalse();
        assertThat(referral.qualificationWindowEndedAt(NOW.plus(Duration.ofDays(30)), SETTINGS)).isTrue();
    }

    @Test
    void onlyOpenAndRewardedReferralsTakeASlotOfTheInvitation() {
        assertThat(ReferralStatus.PENDING.takesASlot()).isTrue();
        assertThat(ReferralStatus.REGISTERED.takesASlot()).isTrue();
        assertThat(ReferralStatus.QUALIFIED.takesASlot()).isTrue();
        assertThat(ReferralStatus.REWARDED.takesASlot()).isTrue();
        assertThat(ReferralStatus.REJECTED.takesASlot()).isFalse();
        assertThat(ReferralStatus.EXPIRED.takesASlot()).isFalse();
        assertThat(ReferralStatus.REWARDED.isOpen()).isFalse();
        assertThat(ReferralStatus.QUALIFIED.isOpen()).isTrue();
    }
}
