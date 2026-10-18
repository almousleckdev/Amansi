package com.amansi.platform.realtime;

import org.junit.jupiter.api.Test;
import org.springframework.mock.env.MockEnvironment;

import static org.assertj.core.api.Assertions.assertThat;

class AllowedOriginsPropertyTests {

    private static String resolved(MockEnvironment environment) {
        return environment.resolvePlaceholders(WebSocketConfiguration.ALLOWED_ORIGINS);
    }

    @Test
    void withoutAnyConfigurationOnlyLocalOriginsAreAllowed() {
        assertThat(resolved(new MockEnvironment())).isEqualTo("http://localhost:*,http://127.0.0.1:*");
    }

    @Test
    void theRealtimePropertyDecidesTheOrigins() {
        var environment = new MockEnvironment().withProperty("amansi.realtime.allowed-origin-patterns", "https://vendor.example.test");

        assertThat(resolved(environment)).isEqualTo("https://vendor.example.test");
    }

    @Test
    void theFormerChatPropertyStillWorksSoAnExistingDeploymentKeepsItsOrigins() {
        var environment = new MockEnvironment().withProperty("amansi.chat.allowed-origin-patterns", "https://old.example.test");

        assertThat(resolved(environment)).isEqualTo("https://old.example.test");
    }

    @Test
    void theRealtimePropertyWinsOverTheFormerChatProperty() {
        var environment = new MockEnvironment()
            .withProperty("amansi.chat.allowed-origin-patterns", "https://old.example.test")
            .withProperty("amansi.realtime.allowed-origin-patterns", "https://new.example.test");

        assertThat(resolved(environment)).isEqualTo("https://new.example.test");
    }
}
