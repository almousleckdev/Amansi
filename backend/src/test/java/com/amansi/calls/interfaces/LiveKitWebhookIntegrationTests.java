package com.amansi.calls.interfaces;

import com.amansi.calls.CallTestBase;
import com.amansi.calls.domain.CallRole;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.ResultActions;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@ExtendWith(OutputCaptureExtension.class)
@TestPropertySource(properties = {
    "amansi.livekit.url=wss://test.livekit.cloud", "amansi.livekit.api-key=APItest",
    "amansi.livekit.api-secret=a-test-secret-that-is-long-enough-to-sign"})
class LiveKitWebhookIntegrationTests extends CallTestBase {

    private static final String SECRET = "a-test-secret-that-is-long-enough-to-sign";

    private UUID callId;

    @BeforeEach
    void bothAreInTheRoom() throws Exception {
        pickUp();
        callId = startedBy(customer);
        act(rider, callId, "accept");
        rooms.arrive(callId, CallRole.CUSTOMER, Instant.now());
        rooms.arrive(callId, CallRole.RIDER, Instant.now());
    }

    @Test
    void aSignedEventConnectsTheCall() throws Exception {
        var body = joined(callId.toString());

        send(body, signature(body, "APItest", SECRET, 300)).andExpect(status().isOk());

        assertThat(statusOf(callId)).isEqualTo("CONNECTED");
    }

    @Test
    void aForgedSignatureAnotherKeyAnAlteredBodyAndAnExpiredTokenAreRefused(CapturedOutput output) throws Exception {
        var body = joined(callId.toString());
        var good = signature(body, "APItest", SECRET, 300);
        var expired = signature(body, "APItest", SECRET, -120);

        send(body, signature(body, "APItest", "another-secret-that-is-long-enough-to-sign", 300))
            .andExpect(status().isBadRequest());
        send(body, signature(body, "APIother", SECRET, 300)).andExpect(status().isBadRequest());
        send(body + " ", good).andExpect(status().isBadRequest());
        send(body, expired).andExpect(status().isBadRequest());
        send(body, "not-a-token").andExpect(status().isBadRequest());
        send(body, withoutChecksum()).andExpect(status().isBadRequest());

        assertThat(statusOf(callId)).isEqualTo("CONNECTING");
        assertThat(output).doesNotContain(good).doesNotContain(expired);
    }

    @Test
    void aMissingHeaderIsRefused() throws Exception {
        mockMvc.perform(post("/api/v1/webhooks/livekit").contentType("application/webhook+json")
            .content(joined(callId.toString()))).andExpect(status().isBadRequest());

        assertThat(statusOf(callId)).isEqualTo("CONNECTING");
    }

    @Test
    void aBodyOver64KilobytesIsRefused() throws Exception {
        var body = " ".repeat(64 * 1024 + 1);

        send(body, signature(body, "APItest", SECRET, 300)).andExpect(status().is(413));
    }

    @Test
    void anEventAboutAnUnknownRoomIsAccepted() throws Exception {
        for (var body : new String[] {
            joined(UUID.randomUUID().toString()), joined("somebody-elses-room"), "{\"event\":\"egress_started\"}"}) {
            send(body, signature(body, "APItest", SECRET, 300)).andExpect(status().isOk());
        }

        assertThat(statusOf(callId)).isEqualTo("CONNECTING");
    }

    @Test
    void aRepeatedOrOutdatedEventChangesNothing() throws Exception {
        var body = joined(callId.toString());
        var signature = signature(body, "APItest", SECRET, 300);
        send(body, signature).andExpect(status().isOk());
        send(body, signature).andExpect(status().isOk());
        assertThat(statusOf(callId)).isEqualTo("CONNECTED");

        act(customer, callId, "hang-up");
        send(body, signature).andExpect(status().isOk());

        assertThat(statusOf(callId)).isEqualTo("ENDED");
        assertThat(history(customer)).hasSize(1);
    }

    @Test
    void whenLiveKitCannotBeAskedItIsToldToSendTheEventAgain() throws Exception {
        var body = joined(callId.toString());
        rooms.goDown();

        send(body, signature(body, "APItest", SECRET, 300)).andExpect(status().is5xxServerError());

        assertThat(statusOf(callId)).isEqualTo("CONNECTING");
    }

    private ResultActions send(String body, String authorization) throws Exception {
        return mockMvc.perform(post("/api/v1/webhooks/livekit").contentType("application/webhook+json").content(body)
            .header("Authorization", authorization));
    }

    private static String joined(String room) {
        return """
            {"event":"participant_joined","id":"EV_1","createdAt":"1798459200","newField":1,
             "room":{"sid":"RM_1","name":"%s"},"participant":{"identity":"rider","state":"ACTIVE"}}
            """.formatted(room);
    }

    private static String signature(String body, String key, String secret, long lifetimeSeconds) throws Exception {
        var checksum = MessageDigest.getInstance("SHA-256").digest(body.getBytes(StandardCharsets.UTF_8));
        return signed(claims(key, lifetimeSeconds).claim("sha256", Base64.getEncoder().encodeToString(checksum)).build(), secret);
    }

    private static String withoutChecksum() throws Exception {
        return signed(claims("APItest", 300).build(), SECRET);
    }

    private static JWTClaimsSet.Builder claims(String key, long lifetimeSeconds) {
        return new JWTClaimsSet.Builder().issuer(key).expirationTime(Date.from(Instant.now().plusSeconds(lifetimeSeconds)));
    }

    private static String signed(JWTClaimsSet claims, String secret) throws Exception {
        var token = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims);
        token.sign(new MACSigner(secret.getBytes(StandardCharsets.UTF_8)));
        return token.serialize();
    }
}
