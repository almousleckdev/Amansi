package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.CallApp;
import com.amansi.notifications.domain.CallDevice;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.MutableClock;
import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.http.Fault;
import com.nimbusds.jose.crypto.ECDSAVerifier;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import tools.jackson.databind.ObjectMapper;

import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.ECPublicKey;
import java.security.spec.ECGenParameterSpec;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalTo;
import static com.github.tomakehurst.wiremock.client.WireMock.equalToJson;
import static com.github.tomakehurst.wiremock.client.WireMock.post;
import static com.github.tomakehurst.wiremock.client.WireMock.postRequestedFor;
import static com.github.tomakehurst.wiremock.client.WireMock.urlEqualTo;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.options;
import static com.github.tomakehurst.wiremock.stubbing.Scenario.STARTED;
import static org.assertj.core.api.Assertions.assertThat;

@ExtendWith(OutputCaptureExtension.class)
class ApplePushClientTests {

    private static final String TOKEN = "ab12".repeat(16);
    private static final String PATH = "/3/device/" + TOKEN;
    private static final Instant NOW = Instant.parse("2026-12-28T12:00:00Z");

    private final WireMockServer production = new WireMockServer(options().dynamicPort());
    private final WireMockServer sandbox = new WireMockServer(options().dynamicPort());
    private final MutableClock clock = new MutableClock(NOW);
    private final UUID callId = UUID.randomUUID();
    private KeyPair keys;
    private ApplePushClient client;

    @BeforeEach
    void start() throws Exception {
        production.start();
        sandbox.start();
        var generator = KeyPairGenerator.getInstance("EC");
        generator.initialize(new ECGenParameterSpec("secp256r1"));
        keys = generator.generateKeyPair();
        client = clientWaiting(Duration.ofSeconds(10));
    }

    @AfterEach
    void stop() {
        production.stop();
        sandbox.stop();
    }

    @Test
    void aCallRingsTheIphoneAsACallAndCarriesOnlyIds() throws Exception {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(200)));

        assertThat(client.ring(phone(CallApp.CUSTOMER, ApplePushEnvironment.PRODUCTION), callId, NOW.plusSeconds(45)))
            .isEqualTo(PushOutcome.DELIVERED);

        production.verify(postRequestedFor(urlEqualTo(PATH))
            .withHeader("apns-push-type", equalTo("voip"))
            .withHeader("apns-topic", equalTo("com.amansi.user.voip"))
            .withHeader("apns-priority", equalTo("10"))
            .withHeader("apns-expiration", equalTo(Long.toString(NOW.plusSeconds(45).getEpochSecond())))
            .withRequestBody(equalToJson("""
                {"aps":{},"type":"INCOMING_CALL","callId":"%s","expiresAt":"2026-12-28T12:00:45Z"}
                """.formatted(callId))));
        var jwt = sentToken(production, 0);
        assertThat(jwt.verify(new ECDSAVerifier((ECPublicKey) keys.getPublic()))).isTrue();
        assertThat(jwt.getHeader().getKeyID()).isEqualTo("KEY1234567");
        assertThat(jwt.getJWTClaimsSet().getIssuer()).isEqualTo("TEAM123456");
        assertThat(jwt.getJWTClaimsSet().getIssueTime()).isEqualTo(NOW);
    }

    @Test
    void aDevelopmentBuildAndTheRiderAppUseTheirOwnServerAndTopic() {
        sandbox.stubFor(post(PATH).willReturn(aResponse().withStatus(200)));

        assertThat(client.ring(phone(CallApp.RIDER, ApplePushEnvironment.SANDBOX), callId, NOW.plusSeconds(45)))
            .isEqualTo(PushOutcome.DELIVERED);

        sandbox.verify(postRequestedFor(urlEqualTo(PATH)).withHeader("apns-topic", equalTo("com.amansi.rider.voip")));
        assertThat(production.getAllServeEvents()).isEmpty();
    }

    @Test
    void theSameAppleTokenIsUsedForFortyMinutes() throws Exception {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(200)));

        ring();
        clock.advance(Duration.ofMinutes(39));
        ring();
        assertThat(sentToken(production, 0).serialize()).isEqualTo(sentToken(production, 1).serialize());

        clock.advance(Duration.ofMinutes(2));
        ring();
        assertThat(sentToken(production, 0).getJWTClaimsSet().getIssueTime()).isEqualTo(NOW.plus(Duration.ofMinutes(41)));
    }

    @Test
    void aPhoneAppleNoLongerKnowsIsReported() {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(410).withBody("{\"reason\":\"Unregistered\"}")));
        assertThat(ring()).isEqualTo(PushOutcome.TOKEN_INVALID);

        production.stubFor(post(PATH).willReturn(aResponse().withStatus(400).withBody("{\"reason\":\"BadDeviceToken\"}")));
        assertThat(ring()).isEqualTo(PushOutcome.TOKEN_INVALID);
    }

    @Test
    void aWrongAppSettingKeepsThePhone() {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(400).withBody("{\"reason\":\"DeviceTokenNotForTopic\"}")));

        assertThat(ring()).isEqualTo(PushOutcome.FAILED);
    }

    @Test
    void everyRefusalSaysWhyInTheLog(CapturedOutput output) {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(400).withBody("{\"reason\":\"BadDeviceToken\"}")));

        ring();

        assertThat(output).contains("BadDeviceToken").doesNotContain(TOKEN);
    }

    @Test
    void aShortAppleFailureIsTriedOnceMore() {
        production.stubFor(post(PATH).inScenario("busy").whenScenarioStateIs(STARTED)
            .willReturn(aResponse().withStatus(503).withBody("{\"reason\":\"ServiceUnavailable\"}")).willSetStateTo("back"));
        production.stubFor(post(PATH).inScenario("busy").whenScenarioStateIs("back").willReturn(aResponse().withStatus(200)));

        assertThat(ring()).isEqualTo(PushOutcome.DELIVERED);
    }

    @Test
    void aRefusedKeyKeepsThePhoneAndLogsTheReasonWithoutAnySecret(CapturedOutput output) throws Exception {
        production.stubFor(post(PATH).willReturn(aResponse().withStatus(403).withBody("{\"reason\":\"InvalidProviderToken\"}")));

        assertThat(ring()).isEqualTo(PushOutcome.FAILED);

        assertThat(output).contains("InvalidProviderToken").doesNotContain(TOKEN)
            .doesNotContain(sentToken(production, 0).serialize());
    }

    @Test
    void anExpiredAppleTokenIsRenewedOnce() throws Exception {
        production.stubFor(post(PATH).inScenario("expired").whenScenarioStateIs(STARTED)
            .willReturn(aResponse().withStatus(403).withBody("{\"reason\":\"ExpiredProviderToken\"}")).willSetStateTo("renewed"));
        production.stubFor(post(PATH).inScenario("expired").whenScenarioStateIs("renewed").willReturn(aResponse().withStatus(200)));

        assertThat(ring()).isEqualTo(PushOutcome.DELIVERED);
    }

    @Test
    void aBrokenConnectionIsTriedOnceMore() {
        production.stubFor(post(PATH).inScenario("broken").whenScenarioStateIs(STARTED)
            .willReturn(aResponse().withFault(Fault.CONNECTION_RESET_BY_PEER)).willSetStateTo("back"));
        production.stubFor(post(PATH).inScenario("broken").whenScenarioStateIs("back").willReturn(aResponse().withStatus(200)));

        assertThat(ring()).isEqualTo(PushOutcome.DELIVERED);
    }

    @Test
    void aSlowAppleIsAFailureAndNotAnException() {
        production.stubFor(post(PATH).willReturn(aResponse().withFixedDelay(3000)));

        assertThat(clientWaiting(Duration.ofMillis(200))
            .ring(phone(CallApp.CUSTOMER, ApplePushEnvironment.PRODUCTION), callId, NOW.plusSeconds(45)))
            .isEqualTo(PushOutcome.FAILED);
    }

    private PushOutcome ring() {
        return client.ring(phone(CallApp.CUSTOMER, ApplePushEnvironment.PRODUCTION), callId, NOW.plusSeconds(45));
    }

    private ApplePushClient clientWaiting(Duration timeout) {
        var properties = new ApplePushProperties(
            Base64.getEncoder().encodeToString(keys.getPrivate().getEncoded()), "KEY1234567", "TEAM123456", "com.amansi.user",
            "com.amansi.rider", production.baseUrl(), sandbox.baseUrl());
        return new ApplePushClient(properties, new ApplePushConnection(
            properties, new ApplePushTokens(properties.settings().orElseThrow(), clock), new ObjectMapper(), timeout));
    }

    private static CallDevice phone(CallApp app, ApplePushEnvironment environment) {
        return new CallDevice(UUID.randomUUID(), app, PushPlatform.IOS, TOKEN, environment, "session", NOW);
    }

    private static SignedJWT sentToken(WireMockServer server, int newestFirst) throws Exception {
        var header = server.getAllServeEvents().get(newestFirst).getRequest().getHeader("authorization");
        assertThat(header).startsWith("bearer ");
        return SignedJWT.parse(header.substring("bearer ".length()));
    }
}
