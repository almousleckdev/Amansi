package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.platform.api.ProviderUnavailableException;
import com.amansi.sharedkernel.PhoneNumber;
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

class OrangeOtpSenderTests {

    private static final String SMS_PATH = "/sms/tel%3A%2B22370000000/requests";

    @RegisterExtension
    static WireMockExtension orange = WireMockExtension.newInstance().options(wireMockConfig().dynamicPort()).build();

    private OrangeOtpSender sender;

    @BeforeEach
    void setUp() {
        var client = OrangeSmsRestClientFactory.create(Duration.ofMillis(500));
        var properties = new OrangeSmsProperties(
            "Basic c2VjcmV0", orange.baseUrl() + "/oauth/v3/token", orange.baseUrl() + "/sms/{sender}/requests",
            "tel:+22370000000", "Naddina");
        var tokens = new OrangeAccessTokenProvider(client, properties, new MutableClock(Instant.parse("2026-10-12T10:00:00Z")));
        sender = new OrangeOtpSender(client, tokens, properties, new OtpSmsMessageComposer());
        orange.stubFor(post("/oauth/v3/token").willReturn(okJson(
            "{\"token_type\":\"Bearer\",\"access_token\":\"token-1\",\"expires_in\":3600}")));
    }

    @Test
    void sendsTheFrenchMessageToTheCustomerWithTheBearerToken() {
        orange.stubFor(post(SMS_PATH).willReturn(created()));

        sender.send(PhoneNumber.of("+22376123456"), "4821");

        orange.verify(1, postRequestedFor(urlEqualTo(SMS_PATH))
            .withHeader("Authorization", equalTo("Bearer token-1"))
            .withHeader("Content-Type", containing("application/json"))
            .withRequestBody(matchingJsonPath("$.outboundSMSMessageRequest.address", equalTo("tel:+22376123456")))
            .withRequestBody(matchingJsonPath("$.outboundSMSMessageRequest.senderAddress", equalTo("tel:+22370000000")))
            .withRequestBody(matchingJsonPath("$.outboundSMSMessageRequest.senderName", equalTo("Naddina")))
            .withRequestBody(matchingJsonPath(
                "$.outboundSMSMessageRequest.outboundSMSTextMessage.message",
                equalTo("Bienvenue chez Naddina! Votre code de vérification est 4821. "
                    + "Valable pendant 5 minutes. Ne le partagez avec personne."))));
    }

    @Test
    void sendsToCustomersOfAnyOperatorAndCountry() {
        orange.stubFor(post(SMS_PATH).willReturn(created()));

        sender.send(PhoneNumber.of("+33612345678"), "1111");

        orange.verify(1, postRequestedFor(urlEqualTo(SMS_PATH))
            .withRequestBody(matchingJsonPath("$.outboundSMSMessageRequest.address", equalTo("tel:+33612345678"))));
    }

    @Test
    void renewsTheTokenAndRetriesOnceWhenOrangeRejectsTheToken() {
        orange.stubFor(post(SMS_PATH).inScenario("expired").whenScenarioStateIs("Started")
            .willReturn(unauthorized()).willSetStateTo("renewed"));
        orange.stubFor(post(SMS_PATH).inScenario("expired").whenScenarioStateIs("renewed").willReturn(created()));

        sender.send(PhoneNumber.of("+22376123456"), "4821");

        orange.verify(2, postRequestedFor(urlEqualTo(SMS_PATH)));
        orange.verify(2, postRequestedFor(urlEqualTo("/oauth/v3/token")));
    }

    @Test
    void failsWhenOrangeStillRejectsTheRenewedToken() {
        orange.stubFor(post(SMS_PATH).willReturn(unauthorized()));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class);
        orange.verify(2, postRequestedFor(urlEqualTo(SMS_PATH)));
    }

    @Test
    void failsWhenOrangeRefusesTheMessage() {
        orange.stubFor(post(SMS_PATH).willReturn(badRequest()));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class);
        orange.verify(1, postRequestedFor(urlEqualTo(SMS_PATH)));
    }

    @Test
    void failsWhenOrangeIsDown() {
        orange.stubFor(post(SMS_PATH).willReturn(serverError()));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void failsWhenOrangeTimesOut() {
        orange.stubFor(post(SMS_PATH).willReturn(created().withFixedDelay(2000)));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class);
    }

    @Test
    void failsWhenNoTokenCanBeObtained() {
        orange.stubFor(post("/oauth/v3/token").willReturn(unauthorized()));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class);
        orange.verify(0, postRequestedFor(urlEqualTo(SMS_PATH)));
    }

    @Test
    void neverExposesTheCodeThePhoneNumberOrTheHeaderInTheFailure() {
        orange.stubFor(post(SMS_PATH).willReturn(serverError()));

        assertThatThrownBy(() -> sender.send(PhoneNumber.of("+22376123456"), "4821"))
            .isInstanceOf(ProviderUnavailableException.class)
            .satisfies(failure -> assertThat(failure.getMessage())
                .doesNotContain("4821")
                .doesNotContain("22376123456")
                .doesNotContain("c2VjcmV0")
                .doesNotContain("token-1"));
    }
}
