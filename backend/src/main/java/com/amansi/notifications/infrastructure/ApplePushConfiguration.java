package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.IphoneCallPush;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.util.Optional;

@Configuration
class ApplePushConfiguration {

    private static final Logger LOG = LoggerFactory.getLogger(ApplePushConfiguration.class);
    private static final Duration TIMEOUT = Duration.ofSeconds(5);

    @Bean
    IphoneCallPush iphoneCallPush(ApplePushProperties properties, ObjectMapper json, Clock clock) {
        return connectionOf(properties, json, clock)
            .<IphoneCallPush>map(apple -> new ApplePushClient(properties, apple))
            .orElseGet(this::withoutSettings);
    }

    @Bean
    IphoneActivityPush iphoneActivityPush(ApplePushProperties properties, ObjectMapper json, Clock clock) {
        return connectionOf(properties, json, clock)
            .<IphoneActivityPush>map(apple -> new AppleActivityClient(properties, apple))
            .orElseGet(UnavailableIphoneActivityPush::new);
    }

    private static Optional<ApplePushConnection> connectionOf(
            ApplePushProperties properties, ObjectMapper json, Clock clock) {
        return properties.settings()
            .map(settings -> new ApplePushConnection(properties, new ApplePushTokens(settings, clock), json, TIMEOUT));
    }

    private IphoneCallPush withoutSettings() {
        LOG.warn("iPhones cannot be called or follow an order on the lock screen: AMANSI_APNS_KEY, AMANSI_APNS_KEY_ID and AMANSI_APNS_TEAM_ID are not set");
        return new UnavailableIphoneCallPush();
    }
}
