package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallRole;
import com.amansi.calls.domain.JoinKey;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.jspecify.annotations.Nullable;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.UUID;

class LiveKitTokens {

    private static final Duration LIFETIME = Duration.ofSeconds(60);
    private static final Duration CLOCK_DIFFERENCE = Duration.ofSeconds(10);

    private final LiveKitSettings settings;
    private final Clock clock;

    LiveKitTokens(LiveKitSettings settings, Clock clock) {
        this.settings = settings;
        this.clock = clock;
    }

    JoinKey joinKey(UUID callId, CallRole role) {
        var expiresAt = expiry();
        var grants = Map.<String, Object>of(
            "roomJoin", true, "room", callId.toString(), "canPublish", true, "canSubscribe", true, "canPublishData", false,
            "canPublishSources", List.of("microphone"));
        return new JoinKey(settings.url(), sign(LiveKitIdentity.of(role), grants, expiresAt), expiresAt);
    }

    String manageRooms() {
        return sign(null, Map.of("roomCreate", true), expiry());
    }

    String inspect(String room) {
        return sign(null, Map.of("roomAdmin", true, "room", room), expiry());
    }

    private Instant expiry() {
        return clock.instant().truncatedTo(ChronoUnit.SECONDS).plus(LIFETIME);
    }

    private String sign(@Nullable String identity, Map<String, Object> grants, Instant expiresAt) {
        var claims = new JWTClaimsSet.Builder()
            .issuer(settings.apiKey())
            .subject(identity)
            .notBeforeTime(Date.from(clock.instant().minus(CLOCK_DIFFERENCE)))
            .expirationTime(Date.from(expiresAt))
            .claim("video", grants)
            .build();
        var token = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims);
        try {
            token.sign(new MACSigner(settings.signingKey()));
        } catch (JOSEException exception) {
            throw new IllegalStateException("a LiveKit token could not be signed", exception);
        }
        return token.serialize();
    }
}
