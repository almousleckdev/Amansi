package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushSender;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.ByteArrayInputStream;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;

@Configuration
class PushConfiguration {

    private static final String APP_NAME = "amansi-push";
    private static final int TIMEOUT_MILLIS = 5_000;

    @Bean
    PushSender pushSender(
            @Value("${amansi.push.firebase-credentials-json:}") String credentialsJson,
            @Value("${amansi.push.firebase-credentials-path:}") String credentialsPath) {
        if (credentialsJson.isBlank() && credentialsPath.isBlank()) {
            return new LoggingPushSender();
        }
        try (var credentials = credentialsStream(credentialsJson, credentialsPath)) {
            var options = optionsFor(GoogleCredentials.fromStream(credentials));
            var app = FirebaseApp.getApps().stream().filter(existing -> APP_NAME.equals(existing.getName())).findFirst()
                .orElseGet(() -> FirebaseApp.initializeApp(options, APP_NAME));
            return new FirebasePushSender(FirebaseMessaging.getInstance(app));
        } catch (IOException failure) {
            throw new IllegalStateException("the Firebase credentials could not be read", failure);
        }
    }

    static FirebaseOptions optionsFor(GoogleCredentials credentials) {
        return FirebaseOptions.builder()
            .setCredentials(credentials)
            .setConnectTimeout(TIMEOUT_MILLIS)
            .setReadTimeout(TIMEOUT_MILLIS)
            .build();
    }

    private InputStream credentialsStream(String credentialsJson, String credentialsPath) throws IOException {
        if (!credentialsJson.isBlank()) {
            return new ByteArrayInputStream(credentialsJson.getBytes(StandardCharsets.UTF_8));
        }
        return new FileInputStream(credentialsPath);
    }
}
