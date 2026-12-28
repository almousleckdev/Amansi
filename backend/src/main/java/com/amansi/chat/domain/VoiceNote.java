package com.amansi.chat.domain;

import java.time.Duration;

public record VoiceNote(String url, Duration duration) {

    public static final Duration SHORTEST = Duration.ofSeconds(1);
    public static final Duration LONGEST = Duration.ofMinutes(2);

    public VoiceNote {
        requireAllowed(duration);
    }

    public static void requireAllowed(Duration duration) {
        if (duration.compareTo(SHORTEST) < 0 || duration.compareTo(LONGEST) > 0) {
            throw new IllegalArgumentException("a voice message must last between 1 second and 2 minutes");
        }
    }
}
