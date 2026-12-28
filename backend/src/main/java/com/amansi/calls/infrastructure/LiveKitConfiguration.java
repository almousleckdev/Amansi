package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.RoomEventVerifier;
import com.amansi.calls.domain.VoiceRooms;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.util.Optional;

@Configuration
class LiveKitConfiguration {

    private static final Duration TIMEOUT = Duration.ofSeconds(4);

    @Bean
    VoiceRooms voiceRooms(LiveKitProperties properties, Clock clock) {
        return voiceRooms(properties.settings(), clock);
    }

    @Bean
    RoomEventVerifier roomEventVerifier(LiveKitProperties properties, ObjectMapper json, Clock clock) {
        return new LiveKitWebhookVerifier(properties.settings(), json, clock);
    }

    VoiceRooms voiceRooms(Optional<LiveKitSettings> settings, Clock clock) {
        return settings
            .<VoiceRooms>map(present -> new LiveKitVoiceRooms(present, new LiveKitTokens(present, clock), TIMEOUT))
            .orElseGet(UnavailableVoiceRooms::new);
    }
}
