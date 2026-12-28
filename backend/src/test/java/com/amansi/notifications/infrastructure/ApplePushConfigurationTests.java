package com.amansi.notifications.infrastructure;

import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

import java.security.KeyPairGenerator;
import java.time.Clock;
import java.util.Base64;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ApplePushConfigurationTests {

    private final ApplePushConfiguration configuration = new ApplePushConfiguration();

    @Test
    void withoutSettingsAnIphoneCannotRing() {
        assertThat(configuration.iphoneCallPush(properties("", "", " "), new ObjectMapper(), Clock.systemUTC()).isConfigured())
            .isFalse();
    }

    @Test
    void theKeyFileIsAcceptedAsItIsAndOnOneLine() throws Exception {
        var generator = KeyPairGenerator.getInstance("EC");
        generator.initialize(256);
        var encoded = Base64.getMimeEncoder(64, new byte[] {'\n'})
            .encodeToString(generator.generateKeyPair().getPrivate().getEncoded());
        var file = "-----BEGIN PRIVATE KEY-----\n" + encoded + "\n-----END PRIVATE KEY-----\n";

        for (var key : new String[] {file, file.replace("\n", "\\n"), encoded.replace("\n", "")}) {
            var push = configuration.iphoneCallPush(properties(key, "KEY1234567", "TEAM123456"), new ObjectMapper(), Clock.systemUTC());
            assertThat(push.isConfigured()).isTrue();
        }
    }

    @Test
    void halfASettingOrABrokenKeyStopsTheStartWithoutShowingIt() {
        for (var broken : new ApplePushProperties[] {
            properties("secret-key-text", "", "TEAM123456"), properties("secret-key-text", "KEY1234567", "TEAM123456")}) {
            assertThatThrownBy(() -> configuration.iphoneCallPush(broken, new ObjectMapper(), Clock.systemUTC()))
                .isInstanceOf(IllegalStateException.class).hasMessageNotContaining("secret-key-text").hasNoCause();
            assertThat(broken.toString()).doesNotContain("secret-key-text");
        }
    }

    private static ApplePushProperties properties(String key, String keyId, String teamId) {
        return new ApplePushProperties(
            key, keyId, teamId, "com.amansi.user", "com.amansi.rider", "https://production.test", "https://sandbox.test");
    }
}
