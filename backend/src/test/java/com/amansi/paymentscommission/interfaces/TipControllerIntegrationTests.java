package com.amansi.paymentscommission.interfaces;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.application.PaymentReconciler;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.ProviderPaymentState;
import com.amansi.paymentscommission.domain.ProviderPaymentStateStatus;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.FixedNoonClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.context.annotation.Primary;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(FixedNoonClockConfiguration.class)
@TestPropertySource(properties = "amansi.payments.stripe.publishable-key=pk_test_example")
class TipControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @TestConfiguration
    static class FakeProviderConfiguration {
        @Bean
        @Primary
        FakePaymentProvider fakePaymentProvider() {
            return new FakePaymentProvider();
        }
    }

    private static final Instant NOON = FixedNoonClockConfiguration.NOON;
    private static final String WEBHOOK = "/api/v1/payments/webhooks/stripe";

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired FakePaymentProvider provider;
    @Autowired DriverAccountRepository driverAccounts;
    @Autowired JdbcTemplate jdbc;
    @Autowired PaymentReconciler reconciler;

    StorefrontSeed seed;
    UUID customerId;
    String customer;
    UUID driverId;
    String driver;
    UUID business;
    UUID location;

    private String bearer(UUID id, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(id, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        provider.reset();
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
        driverId = new DispatchScenario(driverAccounts, seed).approvedDriver();
        driver = bearer(driverId, ActorType.DRIVER);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");
    }

    private static String tipUrl(UUID orderId) {
        return "/api/v1/customer/orders/" + orderId + "/tip";
    }

    private UUID deliveredOrder(String reference, Duration agoDelivered) {
        return seed.deliveredOrderWithRider(customerId, business, location, reference, driverId, NOON.minus(agoDelivered));
    }

    private MockHttpServletRequestBuilder tipRequest(UUID orderId, long amount) {
        return post(tipUrl(orderId)).header("Authorization", customer)
            .contentType(MediaType.APPLICATION_JSON).content("{\"amountMinorUnits\":" + amount + "}");
    }

    private JsonNode body(MockHttpServletRequestBuilder request) throws Exception {
        return objectMapper.readTree(
            mockMvc.perform(request).andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
    }

    private String referenceOf(JsonNode started) {
        return started.get("clientSecret").asText().substring("secret_".length());
    }

    private void providerConfirms(String reference, long amount) {
        provider.providerSays(reference, new ProviderPaymentState(ProviderPaymentStateStatus.SUCCEEDED, amount, "XOF"));
    }

    @Test
    void everyTipRouteRequiresACustomerToken() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00001", Duration.ofHours(1));

        mockMvc.perform(get(tipUrl(orderId))).andExpect(status().isUnauthorized());
        mockMvc.perform(post(tipUrl(orderId)).contentType(MediaType.APPLICATION_JSON).content("{\"amountMinorUnits\":1000}"))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(tipUrl(orderId)).header("Authorization", driver)).andExpect(status().isUnauthorized());
        mockMvc.perform(get("/api/v1/customer/tips")).andExpect(status().isUnauthorized());
    }

    @Test
    void aDeliveredOrderWithinTheWindowCanBeTipped() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00002", Duration.ofHours(1));

        mockMvc.perform(get(tipUrl(orderId)).header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.canTip").value(true))
            .andExpect(jsonPath("$.minAmountMinorUnits").value(500))
            .andExpect(jsonPath("$.maxAmountMinorUnits").value(50000))
            .andExpect(jsonPath("$.currency").value("XOF"));
    }

    @Test
    void anOrderThatIsNotDeliveredCannotBeTipped() throws Exception {
        var orderId = seed.orderWithTotal(customerId, business, location, "AMS-TIP00003", "PREPARING", 6890, NOON);

        mockMvc.perform(get(tipUrl(orderId)).header("Authorization", customer))
            .andExpect(jsonPath("$.canTip").value(false))
            .andExpect(jsonPath("$.reason").value("TIP_ORDER_NOT_DELIVERED"));
        mockMvc.perform(tipRequest(orderId, 1000)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TIP_ORDER_NOT_DELIVERED"));
    }

    @Test
    void someoneElsesOrderCannotBeTipped() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00004", Duration.ofHours(1));
        var stranger = bearer(UUID.randomUUID(), ActorType.CUSTOMER);

        mockMvc.perform(post(tipUrl(orderId)).header("Authorization", stranger)
                .contentType(MediaType.APPLICATION_JSON).content("{\"amountMinorUnits\":1000}"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TIP_ORDER_NOT_DELIVERED"));
    }

    @Test
    void theWindowClosesTwentyFourHoursAfterTheDelivery() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00005", Duration.ofHours(25));

        mockMvc.perform(get(tipUrl(orderId)).header("Authorization", customer))
            .andExpect(jsonPath("$.canTip").value(false))
            .andExpect(jsonPath("$.reason").value("TIP_WINDOW_CLOSED"));
        mockMvc.perform(tipRequest(orderId, 1000)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TIP_WINDOW_CLOSED"));
    }

    @Test
    void amountsOutsideTheLimitsAreRefused() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00006", Duration.ofHours(1));

        mockMvc.perform(tipRequest(orderId, 499)).andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("TIP_AMOUNT_INVALID"));
        mockMvc.perform(tipRequest(orderId, 50_001)).andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("TIP_AMOUNT_INVALID"));
        mockMvc.perform(tipRequest(orderId, 0)).andExpect(status().isBadRequest());
    }

    @Test
    void startingTwiceWithTheSameAmountResumesTheSameTip() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00007", Duration.ofHours(1));

        var first = body(tipRequest(orderId, 1000));
        var second = body(tipRequest(orderId, 1000));

        assertThat(second.get("tipId").asText()).isEqualTo(first.get("tipId").asText());
        assertThat(first.get("publishableKey").asText()).isEqualTo("pk_test_example");
        assertThat(provider.createCalls()).isEqualTo(1);
    }

    @Test
    void changingTheAmountRetiresThePendingTipAndStartsANewOne() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00008", Duration.ofHours(1));

        var first = body(tipRequest(orderId, 1000));
        var second = body(tipRequest(orderId, 2000));

        assertThat(second.get("tipId").asText()).isNotEqualTo(first.get("tipId").asText());
        assertThat(provider.cancelledReferences()).containsExactly(referenceOf(first));
        var statuses = jdbc.queryForList(
            "select status from paymentscommission.tip where order_id = ? order by created_at", String.class, orderId);
        assertThat(statuses).containsExactly("FAILED", "PENDING");
    }

    @Test
    void confirmingAPaidTipCreditsTheRiderAndClosesTheOffer() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00009", Duration.ofHours(1));
        var started = body(tipRequest(orderId, 1500));
        providerConfirms(referenceOf(started), 1500);

        mockMvc.perform(post(tipUrl(orderId) + "/confirm").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CAPTURED"))
            .andExpect(jsonPath("$.amount.amountMinorUnits").value(1500))
            .andExpect(jsonPath("$.orderReference").value("AMS-TIP00009"))
            .andExpect(jsonPath("$.businessName").value("Chez Awa"));

        mockMvc.perform(tipRequest(orderId, 1500)).andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TIP_ALREADY_GIVEN"));
        mockMvc.perform(get(tipUrl(orderId)).header("Authorization", customer))
            .andExpect(jsonPath("$.canTip").value(false))
            .andExpect(jsonPath("$.reason").value("TIP_ALREADY_GIVEN"))
            .andExpect(jsonPath("$.tip.status").value("CAPTURED"));
        mockMvc.perform(get("/api/v1/driver/earnings/summary?period=TODAY").header("Authorization", driver))
            .andExpect(jsonPath("$.tips.amountMinorUnits").value(1500))
            .andExpect(jsonPath("$.available.amountMinorUnits").value(1500));
        mockMvc.perform(get("/api/v1/driver/earnings/transactions").header("Authorization", driver))
            .andExpect(jsonPath("$.items[0].kind").value("TIP"))
            .andExpect(jsonPath("$.items[0].reference").value("AMS-TIP00009"))
            .andExpect(jsonPath("$.items[0].amount.amountMinorUnits").value(1500));
    }

    @Test
    void confirmingBeforeThePaymentSucceedsKeepsTheTipPending() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00010", Duration.ofHours(1));
        body(tipRequest(orderId, 1000));

        mockMvc.perform(post(tipUrl(orderId) + "/confirm").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING"));
        mockMvc.perform(get("/api/v1/driver/earnings/summary?period=TODAY").header("Authorization", driver))
            .andExpect(jsonPath("$.available.amountMinorUnits").value(0));
    }

    @Test
    void theWebhookCapturesATipAndRejectsAWrongAmount() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00011", Duration.ofHours(1));
        var reference = referenceOf(body(tipRequest(orderId, 1000)));

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE)
                .content(FakePaymentProvider.webhook("evt_wrong", PaymentEventType.PAYMENT_SUCCEEDED, reference, 999, "XOF")))
            .andExpect(status().isOk());
        assertThat(seed.webhookEventOutcome("evt_wrong")).isEqualTo("REJECTED");
        assertThat(tipStatus(orderId)).isEqualTo("PENDING");

        mockMvc.perform(post(WEBHOOK).header("Stripe-Signature", FakePaymentProvider.VALID_SIGNATURE)
                .content(FakePaymentProvider.webhook("evt_ok", PaymentEventType.PAYMENT_SUCCEEDED, reference, 1000, "XOF")))
            .andExpect(status().isOk());
        assertThat(seed.webhookEventOutcome("evt_ok")).isEqualTo("APPLIED");
        assertThat(tipStatus(orderId)).isEqualTo("CAPTURED");
    }

    @Test
    void theTipHistoryListsOnlyPaidTipsOfTheCustomer() throws Exception {
        var paidOrder = deliveredOrder("AMS-TIP00012", Duration.ofHours(2));
        var pendingOrder = deliveredOrder("AMS-TIP00013", Duration.ofHours(1));
        providerConfirms(referenceOf(body(tipRequest(paidOrder, 700))), 700);
        mockMvc.perform(post(tipUrl(paidOrder) + "/confirm").header("Authorization", customer)).andExpect(status().isOk());
        body(tipRequest(pendingOrder, 900));

        mockMvc.perform(get("/api/v1/customer/tips").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.items[0].orderReference").value("AMS-TIP00012"))
            .andExpect(jsonPath("$.total").value(1));
        mockMvc.perform(get("/api/v1/customer/tips").header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void theReconcilerSettlesATipWhoseConfirmationNeverArrived() throws Exception {
        var orderId = deliveredOrder("AMS-TIP00014", Duration.ofHours(1));
        var started = body(tipRequest(orderId, 1200));
        providerConfirms(referenceOf(started), 1200);
        seed.ageTipsOfOrder(orderId, Duration.ofMinutes(5));

        reconciler.runOnce();

        assertThat(tipStatus(orderId)).isEqualTo("CAPTURED");
    }

    private String tipStatus(UUID orderId) {
        return jdbc.queryForObject("select status from paymentscommission.tip where order_id = ?", String.class, orderId);
    }
}
