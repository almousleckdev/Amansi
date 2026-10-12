package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.testsupport.MutableClock;
import com.github.tomakehurst.wiremock.junit5.WireMockExtension;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.RegisterExtension;

import java.time.Duration;
import java.time.Instant;

import static com.github.tomakehurst.wiremock.client.WireMock.*;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.wireMockConfig;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class OrangeAccessTokenProviderTests {

    @RegisterExtension
    static WireMockExtension orange = WireMockExtension.newInstance().options(wireMockConfig().dynamicPort()).build();

    private final MutableClock clock = new MutableClock(Instant.parse("2026-10-12T10:00:00Z"));
    private OrangeAccessTokenProvider provider;

    @BeforeEach
    void setUp() {
        var client = OrangeSmsRestClientFactory.create(Duration.ofMillis(500));
        var properties = new OrangeSmsProperties(
            "Basic c2VjcmV0", orange.baseUrl() + "/oauth/v3/token", orange.baseUrl() + "/sms/{sender}/requests",
            "tel:+22370000000", "Naddina");
        provider = new OrangeAccessTokenProvider(client, properties, clock);
    }

    private void tokenResponds(String token, int expiresInSeconds) {
        orange.stubFor(post("/oauth/v3/token").willReturn(okJson(
            "{\"token_type\":\"Bearer\",\"access_token\":\"%s\",\"expires_in\":%d}".formatted(token, expiresInSeconds))));
    }

    @Test
    void requestsATokenWithTheBasicHeaderAndClientCredentialsGrant() {
        tokenResponds("token-1", 3600);

        var token = provider.accessToken();

        assertThat(token).isEqualTo("token-1");
        orange.verify(1, postRequestedFor(urlEqualTo("/oauth/v3/token"))
            .withHeader("Authorization", equalTo("Basic c2VjcmV0"))
            .withHeader("Content-Type", containing("application/x-www-form-urlencoded"))
            .withRequestBody(equalTo("grant_type=client_credentials")));
    }

    @Test
    void reusesTheTokenWhileItIsValid() {
        tokenResponds("token-1", 3600);

        provider.accessToken();
        clock.advance(Duration.ofMinutes(30));
        var second = provider.accessToken();

        assertThat(second).isEqualTo("token-1");
        orange.verify(1, postRequestedFor(urlEqualTo("/oauth/v3/token")));
    }

    @Test
    void renewsTheTokenBeforeItExpires() {
        tokenResponds("token-1", 3600);
        provider.accessToken();
        tokenResponds("token-2", 3600);

        clock.advance(Duration.ofSeconds(3600 - 30));
        var renewed = provider.accessToken();

        assertThat(renewed).isEqualTo("token-2");
        orange.verify(2, postRequestedFor(urlEqualTo("/oauth/v3/token")));
    }

    @Test
    void requestsANewTokenAfterTheCurrentOneIsDiscarded() {
        tokenResponds("token-1", 3600);
        provider.accessToken();
        tokenResponds("token-2", 3600);

        provider.discard();

        assertThat(provider.accessToken()).isEqualTo("token-2");
    }

    @Test
    void failsWhenOrangeRejectsTheCredentials() {
        orange.stubFor(post("/oauth/v3/token").willReturn(unauthorized()));

        assertThatThrownBy(provider::accessToken).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void failsWhenOrangeIsDown() {
        orange.stubFor(post("/oauth/v3/token").willReturn(serverError()));

        assertThatThrownBy(provider::accessToken).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void failsWhenTheResponseHasNoAccessToken() {
        orange.stubFor(post("/oauth/v3/token").willReturn(okJson("{\"token_type\":\"Bearer\"}")));

        assertThatThrownBy(provider::accessToken).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void failsWhenOrangeTimesOut() {
        orange.stubFor(post("/oauth/v3/token").willReturn(okJson("{\"access_token\":\"t\",\"expires_in\":60}")
            .withFixedDelay(2000)));

        assertThatThrownBy(provider::accessToken).isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void neverPutsTheAuthorizationHeaderInTheFailureMessage() {
        orange.stubFor(post("/oauth/v3/token").willReturn(unauthorized()));

        assertThatThrownBy(provider::accessToken)
            .isInstanceOf(ProviderUnavailableException.class)
            .hasMessageNotContaining("c2VjcmV0");
    }
}
