package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.IphoneCallPush;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;

@Configuration
class ApplePushConfiguration {

    private static final Duration TIMEOUT = Duration.ofSeconds(5);

    @Bean
    IphoneCallPush iphoneCallPush(ApplePushProperties properties, ObjectMapper json, Clock clock) {
        return properties.settings()
            .<IphoneCallPush>map(settings -> new ApplePushClient(properties, new ApplePushTokens(settings, clock), json, TIMEOUT))
            .orElseGet(UnavailableIphoneCallPush::new);
    }
}
