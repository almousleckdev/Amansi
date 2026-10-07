package com.amansi.deliverydispatch.domain;

import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DispatchPolicyTests {

    private static DispatchPolicy policy(double radius, int maxOffers, Duration offerLifetime, double speed) {
        return new DispatchPolicy(
            radius, offerLifetime, maxOffers, Duration.ofMinutes(10), Duration.ofSeconds(90), 5, speed, 200);
    }

    @Test
    void minutesRoundUpAndNeverDropBelowOne() {
        var policy = policy(10_000, 3, Duration.ofSeconds(30), 20);

        assertThat(policy.minutesFor(0)).isEqualTo(1);
        assertThat(policy.minutesFor(200)).isEqualTo(1);
        assertThat(policy.minutesFor(2400)).isEqualTo(8);
        assertThat(policy.minutesFor(10_000)).isEqualTo(30);
    }

    @Test
    void limitsMustBePositive() {
        assertThatThrownBy(() -> policy(0, 3, Duration.ofSeconds(30), 20)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> policy(1000, 0, Duration.ofSeconds(30), 20)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> policy(1000, 3, Duration.ZERO, 20)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> policy(1000, 3, Duration.ofSeconds(30), 0)).isInstanceOf(IllegalArgumentException.class);
    }
}
