package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DispatchConfigurationTests {

    private final DispatchConfiguration configuration = new DispatchConfiguration();

    private DispatchPolicy policy(double arrivalRadius, MockEnvironment environment) {
        return configuration.dispatchPolicy(
            10000, Duration.ofSeconds(30), 3, Duration.ofMinutes(10), Duration.ofSeconds(90), 3, 20, arrivalRadius,
            environment);
    }

    @Test
    void checksArrivalLocationByDefault() {
        assertThat(policy(200, new MockEnvironment()).checksArrivalLocation()).isTrue();
    }

    @Test
    void skipsTheArrivalCheckInDevelopmentWhenTheRadiusIsZero() {
        assertThat(policy(0, new MockEnvironment()).checksArrivalLocation()).isFalse();
    }

    @Test
    void refusesToStartInProductionWithoutAnArrivalCheck() {
        var production = new MockEnvironment();
        production.setActiveProfiles("prod");

        assertThatThrownBy(() -> policy(0, production))
            .isInstanceOf(IllegalStateException.class)
            .hasMessageContaining("arrival-radius-meters");
    }

    @Test
    void startsInProductionWithTheArrivalCheckOn() {
        var production = new MockEnvironment();
        production.setActiveProfiles("prod");

        assertThat(policy(200, production).checksArrivalLocation()).isTrue();
    }
}
