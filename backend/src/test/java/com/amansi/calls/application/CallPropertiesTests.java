package com.amansi.calls.application;

import org.junit.jupiter.api.Test;
import org.springframework.boot.context.properties.bind.Binder;
import org.springframework.boot.context.properties.source.MapConfigurationPropertySource;

import java.time.Duration;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class CallPropertiesTests {

    @Test
    void withoutSettingsCallsAreOffAndTheApprovedLimitsApply() {
        var properties = new Binder(new MapConfigurationPropertySource(Map.of()))
            .bindOrCreate("amansi.calls", CallProperties.class);

        assertThat(properties.enabled()).isFalse();
        assertThat(properties.limits().ring()).isEqualTo(Duration.ofSeconds(45));
        assertThat(properties.limits().connect()).isEqualTo(Duration.ofSeconds(20));
        assertThat(properties.limits().longest()).isEqualTo(Duration.ofSeconds(180));
        assertThat(properties.limits().absence()).isEqualTo(Duration.ofSeconds(20));
        assertThat(properties.startsAllowed()).isEqualTo(5);
        assertThat(properties.startsWindow()).isEqualTo(Duration.ofMinutes(10));
    }
}
