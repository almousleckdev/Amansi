package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.startsWith;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@TestPropertySource(properties = "amansi.payments.stripe.publishable-key=pk_test_example")
class PaymentControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @TestConfiguration
    static class FixedNoonWithFakeProvider {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }

        @Bean
        @Primary
        FakePaymentProvider fakePaymentProvider() {
            return new FakePaymentProvider();
        }
    }

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final String WEBHOOK = "/api/v1/payments/webhooks/stripe";
    private static final Pattern PAYMENT_ID = Pattern.compile("\"paymentId\"\\s*:\\s*\"([0-9a-f-]{36})\"");
    private static final Pattern CLIENT_SECRET = Pattern.compile("\"clientSecret\"\\s*:\\s*\"([^\"]+)\"");

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Autowired
    FakePaymentProvider provider;

    StorefrontSeed seed;
    UUID customer;
    String customerToken;
    UUID business;
    UUID location;

    private String tokenFor(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    private static String paymentUrl(UUID orderId) {
        return "/api/v1/customer/orders/" + orderId + "/payment";
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        provider.reset();
        customer = UUID.randomUUID();
        customerToken = tokenFor(customer, ActorType.CUSTOMER);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");
    }

    private UUID pendingOrder(UUID owner, String reference) {
        return seed.orderWithTotal(owner, business, location, reference, "PENDING_PAYMENT", 6890, NOON);
    }

    private String start(UUID orderId) throws Exception {
        return mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
    }

    private static String find(Pattern pattern, String body) {
        var matcher = pattern.matcher(body);
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    private String referenceOf(String startedBody) {
        return find(CLIENT_SECRET, startedBody).substring("secret_".length());
    }

    private static byte[] event(String reference, long amount) {
        return FakePaymentProvider.webhook("evt_1", PaymentEventType.PAYMENT_SUCCEEDED, reference, amount, "XOF");
    }

    @Test
    void everyCustomerRouteRequiresACustomerToken() throws Exception {
        var orderId = pendingOrder(customer, "AMS-AUTH0001");
        var vendorToken = tokenFor(UUID.randomUUID(), ActorType.VENDOR_STAFF);

        mockMvc.perform(post(paymentUrl(orderId))).andExpect(status().isUnauthorized());
        mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(paymentUrl(orderId))).andExpect(status().isUnauthorized());
        mockMvc.perform(get(paymentUrl(orderId)).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
    }

    @Test
    void startingAPaymentReturnsTheClientSecretAndTheOrderTotal() throws Exception {
        var orderId = pendingOrder(customer, "AMS-START001");

        mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(6890))
            .andExpect(jsonPath("$.amount.currency").value("XOF"))
            .andExpect(jsonPath("$.status").value("PENDING"))
            .andExpect(jsonPath("$.clientSecret", startsWith("secret_")))
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void startingTwiceReturnsTheSamePayment() throws Exception {
        var orderId = pendingOrder(customer, "AMS-TWICE001");

        var first = start(orderId);
        var second = start(orderId);

        assertThat(find(PAYMENT_ID, second)).isEqualTo(find(PAYMENT_ID, first));
        assertThat(find(CLIENT_SECRET, second)).isEqualTo(find(CLIENT_SECRET, first));
    }

    @Test
    void aForeignMissingOrPaidOrderIsNotFoundOrConflict() throws Exception {
        var foreign = pendingOrder(UUID.randomUUID(), "AMS-FOREIGN1");
        var placed = seed.orderWithTotal(customer, business, location, "AMS-PLACED01", "PLACED", 6890, NOON);

        mockMvc.perform(post(paymentUrl(foreign)).header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        mockMvc.perform(post(paymentUrl(UUID.randomUUID())).header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        mockMvc.perform(post(paymentUrl(placed)).header("Authorization", customerToken))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));
    }

    @Test
    void aProviderOutageIsABadGateway() throws Exception {
        var orderId = pendingOrder(customer, "AMS-OUTAGE01");
        provider.failCreates(true);

        mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isBadGateway())
            .andExpect(jsonPath("$.code").value("PROVIDER_UNAVAILABLE"))
            .andExpect(jsonPath("$.detail").value("payment provider is unavailable"));
    }

    @Test
    void theStatusEndpointNeverReturnsTheSecret() throws Exception {
        var orderId = pendingOrder(customer, "AMS-STATUS01");
        var otherToken = tokenFor(UUID.randomUUID(), ActorType.CUSTOMER);

        mockMvc.perform(get(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isNotFound());
        var started = start(orderId);

        mockMvc.perform(get(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.paymentId").value(find(PAYMENT_ID, started)))
            .andExpect(jsonPath("$.status").value("PENDING"))
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(6890))
            .andExpect(jsonPath("$.clientSecret").doesNotExist());
        mockMvc.perform(get(paymentUrl(orderId)).header("Authorization", otherToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void theWebhookNeedsNoBearerTokenButAValidSignature() throws Exception {
        var orderId = pendingOrder(customer, "AMS-HOOK0001");
        var reference = referenceOf(start(orderId));

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", "forged").content(event(reference, 6890)))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.detail").value("invalid webhook signature"));
        mockMvc.perform(post(WEBHOOK).content(event(reference, 6890)))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.detail").value("invalid webhook signature"));
        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE).content(event(reference, 6890)))
            .andExpect(status().isOk())
            .andExpect(content().string(""));
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE)
                .content(FakePaymentProvider.webhook("evt_2", PaymentEventType.PAYMENT_SUCCEEDED, "pi_unknown", 6890, "XOF")))
            .andExpect(status().isOk());
    }

    private static byte[] paddedEvent(String reference, int totalBytes) {
        var event = new String(event(reference, 6890), StandardCharsets.UTF_8) + "|";
        return (event + "x".repeat(totalBytes - event.length())).getBytes(StandardCharsets.UTF_8);
    }

    @Test
    void aWebhookBodyOverTheCapIsRefusedBeforeAnythingIsProcessed() throws Exception {
        var orderId = pendingOrder(customer, "AMS-LARGE001");
        var reference = referenceOf(start(orderId));

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE)
                .content(paddedEvent(reference, 64 * 1024 + 1)))
            .andExpect(status().is(413))
            .andExpect(jsonPath("$.code").value("PAYLOAD_TOO_LARGE"))
            .andExpect(jsonPath("$.detail").value("the webhook body is too large"));

        assertThat(seed.orderStatus(orderId)).isEqualTo("PENDING_PAYMENT");
        assertThat(seed.webhookEventCount()).isZero();
    }

    @Test
    void aWebhookBodyExactlyAtTheCapIsProcessed() throws Exception {
        var orderId = pendingOrder(customer, "AMS-LARGE002");
        var reference = referenceOf(start(orderId));

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE)
                .content(paddedEvent(reference, 64 * 1024)))
            .andExpect(status().isOk());

        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
    }

    @Test
    void theWebhookUsesTheRawBodyAndIgnoresTheContentType() throws Exception {
        var orderId = pendingOrder(customer, "AMS-RAW00001");
        var reference = referenceOf(start(orderId));

        mockMvc.perform(post(WEBHOOK).contentType(MediaType.TEXT_PLAIN)
                .header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE).content(event(reference, 6890)))
            .andExpect(status().isOk());

        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
    }

    @Test
    void startingAPaymentGivesTheAppTheStripePublishableKey() throws Exception {
        var orderId = pendingOrder(customer, "AMS-PUBKEY01");

        mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.publishableKey").value("pk_test_example"));
    }

    @Test
    void theStatusNeverCarriesTheKeyOrTheSecret() throws Exception {
        var orderId = pendingOrder(customer, "AMS-PUBKEY02");
        start(orderId);

        mockMvc.perform(get(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.publishableKey").doesNotExist())
            .andExpect(jsonPath("$.clientSecret").doesNotExist());
    }

    @Test
    void confirmingAsksTheProviderAndReturnsThePaymentStatus() throws Exception {
        var orderId = pendingOrder(customer, "AMS-CONFIRM1");
        var reference = referenceOf(start(orderId));
        mockMvc.perform(post(paymentUrl(orderId) + "/confirm").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING"));

        provider.providerSays(reference, new ProviderPaymentState(ProviderPaymentStateStatus.SUCCEEDED, 6890, "XOF"));

        mockMvc.perform(post(paymentUrl(orderId) + "/confirm").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CAPTURED"))
            .andExpect(jsonPath("$.clientSecret").doesNotExist());
        assertThat(seed.orderStatus(orderId)).isEqualTo("PLACED");
    }

    @Test
    void confirmingIsOnlyForTheCustomerWhoOwnsTheOrder() throws Exception {
        var orderId = pendingOrder(customer, "AMS-CONFIRM2");
        start(orderId);
        var stranger = tokenFor(UUID.randomUUID(), ActorType.CUSTOMER);

        mockMvc.perform(post(paymentUrl(orderId) + "/confirm")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(paymentUrl(orderId) + "/confirm").header("Authorization", stranger))
            .andExpect(status().isNotFound());
    }

    @Test
    void confirmingBeforeAnyPaymentWasStartedIsNotFound() throws Exception {
        var orderId = pendingOrder(customer, "AMS-CONFIRM3");

        mockMvc.perform(post(paymentUrl(orderId) + "/confirm").header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void startingAPaymentForAClosedRestaurantIsAConflictWithTheReason() throws Exception {
        var orderId = pendingOrder(customer, "AMS-CLOSED01");
        seed.setLocationStatus(location, "CLOSED");

        mockMvc.perform(post(paymentUrl(orderId)).header("Authorization", customerToken))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.detail").value("the restaurant is closed now, so this order cannot be paid"));
    }
}
