package com.amansi.calls;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

@TestConfiguration
public class FakeVoiceRoomsConfiguration {

    @Bean
    @Primary
    FakeVoiceRooms fakeVoiceRooms() {
        return new FakeVoiceRooms();
    }

    @Bean
    @Primary
    RecordingIphoneCallPush recordingIphoneCallPush() {
        return new RecordingIphoneCallPush();
    }
}
