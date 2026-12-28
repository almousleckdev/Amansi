package com.amansi.notifications.infrastructure;

import com.google.auth.oauth2.AccessToken;
import com.google.auth.oauth2.GoogleCredentials;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.Date;

import static org.assertj.core.api.Assertions.assertThat;

class PushConfigurationTests {

    @Test
    void firebaseIsNotWaitedForWithoutALimit() {
        var credentials = GoogleCredentials.create(new AccessToken("test", Date.from(Instant.now().plusSeconds(60))));

        var options = PushConfiguration.optionsFor(credentials);

        assertThat(options.getConnectTimeout()).isEqualTo(5000);
        assertThat(options.getReadTimeout()).isEqualTo(5000);
    }
}
