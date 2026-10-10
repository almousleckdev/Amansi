package com.amansi.referrals.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class RewardTermsTests {

    @Test
    void aFixedRewardWithALimitAndAMinimumOrderIsValid() {
        var terms = new RewardTerms(true, RewardKind.FIXED, 1_000L, null, 3_000L, 30);

        assertThat(terms.value()).isEqualTo(1_000);
        assertThat(terms.minimumOrderMinorUnits()).isEqualTo(3_000);
        assertThat(terms.validDays()).isEqualTo(30);
    }

    @Test
    void aPercentageIsBetweenOneBasisPointAndOneHundredPercent() {
        assertThat(new RewardTerms(true, RewardKind.PERCENTAGE, 10_000L, 2_000L, null, 7).value()).isEqualTo(10_000);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.PERCENTAGE, 10_001L, null, null, 7))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void nonsenseIsRefused() {
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, 0L, null, null, 7)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, -5L, null, null, 7)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, 500L, 0L, null, 7)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, 500L, null, 0L, 7)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, 500L, null, null, 0)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new RewardTerms(true, RewardKind.FIXED, 500L, null, null, 366)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void eachChangeOfPolicyIsANewVersionAndTheOldOnesAreKept() {
        var admin = UUID.randomUUID();
        var first = RewardPolicy.firstVersion(RewardSide.INVITER, new RewardTerms(true, RewardKind.FIXED, 500L, null, null, 30), admin, Instant.EPOCH);

        var second = first.next(new RewardTerms(false, RewardKind.FIXED, 800L, null, null, 30), admin, Instant.EPOCH.plusSeconds(1));

        assertThat(first.version()).isEqualTo(1);
        assertThat(second.version()).isEqualTo(2);
        assertThat(second.id()).isNotEqualTo(first.id());
        assertThat(second.side()).isEqualTo(RewardSide.INVITER);
        assertThat(first.enabled()).isTrue();
        assertThat(second.enabled()).isFalse();
    }
}
