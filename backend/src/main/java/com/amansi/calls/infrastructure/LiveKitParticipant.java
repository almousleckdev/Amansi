package com.amansi.calls.infrastructure;

import com.fasterxml.jackson.annotation.JsonAlias;
import com.fasterxml.jackson.annotation.JsonIgnoreProperties;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

@JsonIgnoreProperties(ignoreUnknown = true)
record LiveKitParticipant(
    @Nullable String identity,
    @Nullable String state,
    @JsonAlias("joined_at") @Nullable Long joinedAt,
    @JsonAlias("joined_at_ms") @Nullable Long joinedAtMs) {

    private static final String AUDIO_READY = "ACTIVE";

    boolean hasSound() {
        return AUDIO_READY.equals(state);
    }

    Instant since() {
        if (joinedAtMs != null && joinedAtMs > 0) {
            return Instant.ofEpochMilli(joinedAtMs);
        }
        return joinedAt == null ? Instant.EPOCH : Instant.ofEpochSecond(joinedAt);
    }
}
