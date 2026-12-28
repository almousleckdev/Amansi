package com.amansi.calls.infrastructure;

import org.junit.jupiter.api.Test;

import java.time.Clock;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LiveKitConfigurationTests {

    private static final String SECRET = "a-test-secret-that-is-long-enough-to-sign";

    private final LiveKitConfiguration configuration = new LiveKitConfiguration();

    @Test
    void withoutSettingsCallsAreUnavailable() {
        assertThat(configuration.voiceRooms(LiveKitSettings.of("", "", " "), Clock.systemUTC()).isAvailable()).isFalse();
    }

    @Test
    void withAllSettingsCallsAreAvailable() {
        var settings = LiveKitSettings.of("wss://test.livekit.cloud", "APItest", SECRET);

        assertThat(configuration.voiceRooms(settings, Clock.systemUTC()).isAvailable()).isTrue();
    }

    @Test
    void halfASettingStopsTheStartWithoutShowingAValue() {
        assertThatThrownBy(() -> LiveKitSettings.of("wss://test.livekit.cloud", "", SECRET))
            .isInstanceOf(IllegalStateException.class).hasMessageNotContaining(SECRET);
        assertThatThrownBy(() -> LiveKitSettings.of("", "APItest", SECRET)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void aShortSecretStopsTheStartWithoutShowingIt() {
        assertThatThrownBy(() -> LiveKitSettings.of("wss://test.livekit.cloud", "APItest", "too-short"))
            .isInstanceOf(IllegalStateException.class).hasMessageNotContaining("too-short");
    }

    @Test
    void anAddressThatIsNotAWebSocketStopsTheStart() {
        assertThatThrownBy(() -> LiveKitSettings.of("https://test.livekit.cloud", "APItest", SECRET))
            .isInstanceOf(IllegalStateException.class);
    }
}
