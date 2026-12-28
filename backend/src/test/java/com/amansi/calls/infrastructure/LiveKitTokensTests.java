package com.amansi.calls.infrastructure;

import com.amansi.calls.domain.CallRole;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.Test;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class LiveKitTokensTests {

    private static final Instant NOW = Instant.parse("2026-12-28T12:00:00Z");
    private static final String SECRET = "a-test-secret-that-is-long-enough-to-sign";
    private static final LiveKitSettings SETTINGS =
        LiveKitSettings.of("wss://test.livekit.cloud", "APItest", SECRET).orElseThrow();

    private final LiveKitTokens tokens = new LiveKitTokens(SETTINGS, Clock.fixed(NOW, ZoneOffset.UTC));

    @Test
    void aKeyOpensOneRoomForOnePersonsMicrophone() throws Exception {
        var callId = UUID.randomUUID();

        var key = tokens.joinKey(callId, CallRole.RIDER);

        assertThat(key.url()).isEqualTo("wss://test.livekit.cloud");
        assertThat(key.expiresAt()).isEqualTo(NOW.plusSeconds(60));
        var claims = verified(key.token()).getJWTClaimsSet();
        assertThat(claims.getIssuer()).isEqualTo("APItest");
        assertThat(claims.getSubject()).isEqualTo("rider");
        assertThat(claims.getExpirationTime()).isEqualTo(NOW.plusSeconds(60));
        assertThat(claims.getJSONObjectClaim("video")).isEqualTo(Map.of(
            "roomJoin", true, "room", callId.toString(), "canPublish", true, "canSubscribe", true, "canPublishData", false,
            "canPublishSources", List.of("microphone")));
    }

    @Test
    void theBackendsOwnTokensGiveOnlyWhatOneRequestNeeds() throws Exception {
        assertThat(verified(tokens.manageRooms()).getJWTClaimsSet().getJSONObjectClaim("video"))
            .isEqualTo(Map.of("roomCreate", true));
        assertThat(verified(tokens.inspect("room-1")).getJWTClaimsSet().getJSONObjectClaim("video"))
            .isEqualTo(Map.of("roomAdmin", true, "room", "room-1"));
    }

    @Test
    void aKeyNeverAppearsInText() {
        var key = tokens.joinKey(UUID.randomUUID(), CallRole.CUSTOMER);

        assertThat(key.toString()).doesNotContain(key.token());
        assertThat(SETTINGS.toString()).doesNotContain(SECRET);
    }

    private static SignedJWT verified(String token) throws Exception {
        var jwt = SignedJWT.parse(token);
        assertThat(jwt.verify(new MACVerifier(SECRET.getBytes(StandardCharsets.UTF_8)))).isTrue();
        return jwt;
    }
}
