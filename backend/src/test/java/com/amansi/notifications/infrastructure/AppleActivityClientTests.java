package com.amansi.notifications.infrastructure;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.OrderProgressCard;
import com.amansi.notifications.domain.OrderProgressStage;
import com.amansi.notifications.domain.PushOutcome;
import com.github.tomakehurst.wiremock.WireMockServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.ObjectMapper;

import java.security.KeyPairGenerator;
import java.time.Clock;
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
import static org.assertj.core.api.Assertions.assertThat;

class AppleActivityClientTests {

    private static final AppleActivityToken TOKEN =
        new AppleActivityToken("ab12".repeat(16), ApplePushEnvironment.SANDBOX);
    private static final String PATH = "/3/device/" + TOKEN.value();
    private static final Instant NOW = Instant.parse("2026-12-29T12:00:00Z");
    private static final long SECOND = NOW.getEpochSecond();

    private final WireMockServer apple = new WireMockServer(options().dynamicPort());
    private final UUID orderId = UUID.randomUUID();
    private AppleActivityClient client;

    @BeforeEach
    void start() throws Exception {
        apple.start();
        apple.stubFor(post(PATH).willReturn(aResponse().withStatus(200)));
        var generator = KeyPairGenerator.getInstance("EC");
        generator.initialize(256);
        var properties = new ApplePushProperties(
            Base64.getEncoder().encodeToString(generator.generateKeyPair().getPrivate().getEncoded()), "KEY1234567",
            "TEAM123456", "com.amansi.user", "com.amansi.rider", "http://unused.test", apple.baseUrl());
        client = new AppleActivityClient(properties, new ApplePushConnection(
            properties, new ApplePushTokens(properties.settings().orElseThrow(), Clock.systemUTC()), new ObjectMapper(),
            Duration.ofSeconds(10)));
    }

    @AfterEach
    void stop() {
        apple.stop();
    }

    @Test
    void theStartNamesTheOrderAndCarriesTheFirstCard() {
        assertThat(client.start(TOKEN, card(OrderProgressStage.COOKING, null))).isEqualTo(PushOutcome.DELIVERED);

        apple.verify(postRequestedFor(urlEqualTo(PATH))
            .withHeader("apns-push-type", equalTo("liveactivity"))
            .withHeader("apns-topic", equalTo("com.amansi.user.push-type.liveactivity"))
            .withRequestBody(equalToJson("""
                {"aps":{"timestamp":%d,"event":"start","stale-date":%d,"attributes-type":"OrderProgressAttributes",
                "attributes":{"orderId":"%s"},"alert":{"title":"Title","body":""},
                "content-state":{"stage":"COOKING","title":"Title","percent":20}}}
                """.formatted(SECOND, SECOND + 3600, orderId))));
    }

    @Test
    void anUpdateReplacesTheCard() {
        client.update(TOKEN, card(OrderProgressStage.RIDER_COMING, "Detail"));

        apple.verify(postRequestedFor(urlEqualTo(PATH)).withRequestBody(equalToJson("""
            {"aps":{"timestamp":%d,"event":"update","stale-date":%d,
            "content-state":{"stage":"RIDER_COMING","title":"Title","detail":"Detail","percent":74}}}
            """.formatted(SECOND, SECOND + 3600))));
    }

    @Test
    void aClosedOrderLeavesTheLockScreenAtOnce() {
        client.update(TOKEN, card(OrderProgressStage.CLOSED, null));

        apple.verify(postRequestedFor(urlEqualTo(PATH)).withRequestBody(equalToJson("""
            {"aps":{"event":"end","dismissal-date":%d}}
            """.formatted(SECOND), true, true)));
    }

    private OrderProgressCard card(OrderProgressStage stage, String detail) {
        return new OrderProgressCard(orderId, stage, "Title", detail, NOW);
    }
}
