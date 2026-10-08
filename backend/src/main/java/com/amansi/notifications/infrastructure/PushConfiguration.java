package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.PushSender;
import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.FirebaseMessaging;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.io.FileInputStream;
import java.io.IOException;

@Configuration
class PushConfiguration {

    private static final String APP_NAME = "amansi-push";

    @Bean
    PushSender pushSender(@Value("${amansi.push.firebase-credentials-path:}") String credentialsPath) {
        if (credentialsPath.isBlank()) {
            return new LoggingPushSender();
        }
        try (var credentials = new FileInputStream(credentialsPath)) {
            var options = FirebaseOptions.builder().setCredentials(GoogleCredentials.fromStream(credentials)).build();
            var app = FirebaseApp.getApps().stream().filter(existing -> APP_NAME.equals(existing.getName())).findFirst()
                .orElseGet(() -> FirebaseApp.initializeApp(options, APP_NAME));
            return new FirebasePushSender(FirebaseMessaging.getInstance(app));
        } catch (IOException failure) {
            throw new IllegalStateException("the Firebase credentials file could not be read: " + credentialsPath, failure);
        }
    }
}
