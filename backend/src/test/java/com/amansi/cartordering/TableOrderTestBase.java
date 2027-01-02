package com.amansi.cartordering;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.paymentscommission.application.PaymentReconciler;
import com.amansi.paymentscommission.application.WebhookService;
import com.amansi.paymentscommission.domain.PaymentEventType;
import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.paymentscommission.domain.PaymentSystemRepository;
import com.amansi.testsupport.FakePaymentProvider;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
import org.awaitility.Awaitility;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.function.Function;
import java.util.stream.IntStream;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({MutableClockConfiguration.class, TableOrderTestConfiguration.class})
public abstract class TableOrderTestBase extends PostgresRedisIntegrationTest {

    protected static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    protected static final long RICE = 2500;

    @Autowired
    protected MutableClock clock;

    @Autowired
    protected MockMvc mockMvc;

    @Autowired
    protected TokenService tokens;

    @Autowired
    protected FakePaymentProvider provider;

    @Autowired
    protected WebhookService webhooks;

    @Autowired
    protected PaymentReconciler reconciler;

    @Autowired
    protected PaymentSystemRepository payments;

    protected StorefrontSeed seed;
    protected UUID business;
    protected UUID location;
    protected UUID table;
    protected UUID rice;
    protected UUID customer;
    protected String client;
    protected String owner;

    @BeforeEach
    void seedRestaurantWithTables() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        clock.advance(Duration.between(clock.instant(), NOON));
        provider.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        seed.ordersAtTheTable(business, location);
        table = seed.diningTable(business, location, 6, true);
        rice = seed.product(business, seed.category("Plats", "ACTIVE"), "Riz gras", RICE, "ACTIVE");
        customer = seed.customer("Awa Traore");
        client = clientToken(customer);
        owner = staffToken("OWNER");
    }

    protected String clientToken(UUID customerId) {
        return token(customerId, ActorType.CUSTOMER);
    }

    protected String staffToken(String role) {
        return token(seed.staffAccount(business, role), ActorType.VENDOR_STAFF);
    }

    protected String token(UUID accountId, ActorType type) {
        return "Bearer " + tokens.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    protected ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    protected ResultActions read(String url, String token) throws Exception {
        return mockMvc.perform(get(url).header("Authorization", token));
    }

    protected ResultActions post(String url, String token) throws Exception {
        return send(MockMvcRequestBuilders.post(url), token, "{}");
    }

    protected static String order(String payment, int quantity, long total, UUID requestId, UUID productId) {
        return """
            {"payment":"%s","lines":[{"productId":"%s","quantity":%d}],
             "expectedTotal":{"amountMinorUnits":%d,"currency":"XOF"},"requestId":"%s"}
            """.formatted(payment, productId, quantity, total, requestId);
    }

    protected String riceOrder(String payment, int quantity) {
        return order(payment, quantity, RICE * quantity, UUID.randomUUID(), rice);
    }

    protected ResultActions orderAt(UUID tableId, String token, String order) throws Exception {
        clock.advance(Duration.ofSeconds(1));
        return send(MockMvcRequestBuilders.post("/api/v1/customer/table-visits"), token,
            "{\"tableCode\":\"%s\",\"partySize\":2,\"order\":%s}".formatted(seed.tableCode(tableId), order));
    }

    protected ResultActions add(String visitId, String token, String order) throws Exception {
        clock.advance(Duration.ofSeconds(1));
        return send(MockMvcRequestBuilders.post("/api/v1/customer/table-visits/" + visitId + "/orders"), token, order);
    }

    protected String visitWith(String payment, int quantity) throws Exception {
        return value(orderAt(table, client, riceOrder(payment, quantity)).andExpect(status().isCreated()), "$.id");
    }

    protected String lastOrderOf(String visitId) throws Exception {
        List<String> ids = value(read("/api/v1/customer/table-visits/" + visitId, client), "$.orders[*].id");
        return ids.getLast();
    }

    protected ResultActions answer(String orderId, String action) throws Exception {
        return send(MockMvcRequestBuilders.post("/api/v1/vendor/table-orders/" + orderId + "/" + action), owner,
            "{\"reason\":\"Plus de riz\"}");
    }

    protected void serve(String orderId) throws Exception {
        answer(orderId, "accept").andExpect(status().isOk());
        answer(orderId, "prepare").andExpect(status().isOk());
        answer(orderId, "serve").andExpect(status().isOk());
    }

    protected ResultActions collect(String visitId, String token, long amount, UUID requestId) throws Exception {
        return send(MockMvcRequestBuilders.post("/api/v1/vendor/table-visits/" + visitId + "/cash"), token,
            "{\"amount\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"},\"requestId\":\"%s\"}".formatted(amount, requestId));
    }

    protected String startPayment(String orderId) throws Exception {
        return startPayment(orderId, client);
    }

    protected String startPayment(String orderId, String payer) throws Exception {
        post("/api/v1/customer/orders/" + orderId + "/payment", payer).andExpect(status().is2xxSuccessful());
        return payments.findByStatus(PaymentStatus.PENDING, 10).stream()
            .filter(payment -> payment.orderId().toString().equals(orderId)).findFirst().orElseThrow().providerReference();
    }

    protected void paymentArrives(String reference, long amount) {
        webhooks.handle(
            FakePaymentProvider.webhook("evt_" + reference, PaymentEventType.PAYMENT_SUCCEEDED, reference, amount, "XOF"),
            FakePaymentProvider.VALID_SIGNATURE);
    }

    protected void payInTheApp(String orderId, long amount) throws Exception {
        paymentArrives(startPayment(orderId), amount);
    }

    protected void payInTheApp(String orderId, String payer, long amount) throws Exception {
        paymentArrives(startPayment(orderId, payer), amount);
    }

    protected void restaurantIsTold(String type, int times) {
        isTold("/api/v1/vendor/notifications", owner, type, times);
    }

    protected void customerIsTold(String token, String type, int times) {
        isTold("/api/v1/customer/notifications", token, type, times);
    }

    protected void isTold(String url, String token, String type, int times) {
        Awaitility.await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            read(url, token)
                .andExpect(jsonPath("$.items[?(@.type == '" + type + "')]", hasSize(times))));
    }

    protected static <T> T value(ResultActions answer, String path) throws Exception {
        return JsonPath.read(answer.andReturn().getResponse().getContentAsString(), path);
    }

    protected static List<Integer> atTheSameTime(int times, Function<Integer, ResultActions> action) throws Exception {
        var start = new CountDownLatch(1);
        try (var executor = Executors.newFixedThreadPool(times)) {
            var running = IntStream.range(0, times).mapToObj(index -> executor.submit(() -> {
                start.await();
                return action.apply(index).andReturn().getResponse().getStatus();
            })).toList();
            start.countDown();
            var statuses = new ArrayList<Integer>();
            for (var one : running) {
                statuses.add(one.get(30, TimeUnit.SECONDS));
            }
            return statuses;
        }
    }
}
