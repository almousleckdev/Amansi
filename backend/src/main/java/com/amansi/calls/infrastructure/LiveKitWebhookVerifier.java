package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.InvalidRoomEventException;
import com.amansi.calls.domain.RoomEventVerifier;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.ObjectMapper;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.text.ParseException;
import java.time.Clock;
import java.time.Duration;
import java.util.Base64;
import java.util.Optional;
import java.util.UUID;

class LiveKitWebhookVerifier implements RoomEventVerifier {

    private static final Duration CLOCK_DIFFERENCE = Duration.ofSeconds(30);

    private final Optional<LiveKitSettings> settings;
    private final ObjectMapper json;
    private final Clock clock;

    LiveKitWebhookVerifier(Optional<LiveKitSettings> settings, ObjectMapper json, Clock clock) {
        this.settings = settings;
        this.json = json;
        this.clock = clock;
    }

    @Override
    public Optional<UUID> callIn(byte[] body, String authorization) {
        var expected = settings.orElseThrow(InvalidRoomEventException::new);
        try {
            var token = SignedJWT.parse(authorization);
            var claims = token.getJWTClaimsSet();
            if (!token.verify(new MACVerifier(expected.signingKey()))
                    || !expected.apiKey().equals(claims.getIssuer())
                    || isExpired(claims)
                    || !isChecksumOf(body, claims.getStringClaim("sha256"))) {
                throw new InvalidRoomEventException();
            }
            return callId(json.readTree(body).path("room").path("name").asString(""));
        } catch (ParseException | JOSEException | JacksonException unreadable) {
            throw new InvalidRoomEventException();
        }
    }

    private boolean isExpired(JWTClaimsSet claims) {
        var expiry = claims.getExpirationTime();
        return expiry == null || clock.instant().minus(CLOCK_DIFFERENCE).isAfter(expiry.toInstant());
    }

    private static boolean isChecksumOf(byte[] body, String claimed) {
        if (claimed == null) {
            return false;
        }
        var actual = Base64.getEncoder().encodeToString(sha256(body));
        return MessageDigest.isEqual(
            actual.getBytes(StandardCharsets.UTF_8), claimed.getBytes(StandardCharsets.UTF_8));
    }

    private static byte[] sha256(byte[] body) {
        try {
            return MessageDigest.getInstance("SHA-256").digest(body);
        } catch (NoSuchAlgorithmException impossible) {
            throw new IllegalStateException(impossible);
        }
    }

    private static Optional<UUID> callId(String room) {
        try {
            return Optional.of(UUID.fromString(room));
        } catch (IllegalArgumentException notOurs) {
            return Optional.empty();
        }
    }
}
