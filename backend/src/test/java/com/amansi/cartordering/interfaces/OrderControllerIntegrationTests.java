package com.amansi.cartordering.interfaces;

import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.Future;
import java.util.concurrent.Executors;
import java.util.concurrent.CountDownLatch;
import java.util.HashSet;
import java.util.ArrayList;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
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
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import java.util.regex.Pattern;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.matchesPattern;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class OrderControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-26T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final String CART = "/api/v1/customer/cart";
    private static final String QUOTE = "/api/v1/customer/checkout/quote";
    private static final String ORDERS = "/api/v1/customer/orders";
    private static final Pattern ORDER_ID = Pattern.compile("\"id\"\\s*:\\s*\"([0-9a-f-]{36})\"");
    private static final Pattern TOTAL = Pattern.compile("\"total\"\\s*:\\s*\\{\\s*\"amountMinorUnits\"\\s*:\\s*(\\d+)");
    private static final String ONE_OFF =
        "\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"blue gate near Total\","
            + "\"recipientName\":\"Awa Traore\",\"recipientPhone\":\"+22370000000\"";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID customerId;
    String customerToken;
    String otherCustomerToken;
    UUID business;
    UUID location;
    UUID riz;
    UUID regular;

    private String tokenFor(ActorType type) {
        return tokenFor(UUID.randomUUID(), type);
    }

    private String tokenFor(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerId = UUID.randomUUID();
        customerToken = tokenFor(customerId, ActorType.CUSTOMER);
        otherCustomerToken = tokenFor(ActorType.CUSTOMER);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
    }

    private void fillCart(String token, int quantity) throws Exception {
        mockMvc.perform(post(CART + "/items").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"locationId\":\"%s\",\"productId\":\"%s\",\"optionIds\":[\"%s\"],\"quantity\":%d}"
                    .formatted(location, riz, regular, quantity)))
            .andExpect(status().isCreated());
    }

    private long quotedTotal(String token) throws Exception {
        var body = mockMvc.perform(post(QUOTE).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        var matcher = TOTAL.matcher(body);
        assertThat(matcher.find()).isTrue();
        return Long.parseLong(matcher.group(1));
    }

    private static String placeBody(String address, long total) {
        return "{%s,\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"}}".formatted(address, total);
    }

    private MvcResult place(String token, long total) throws Exception {
        return mockMvc.perform(post(ORDERS).header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isCreated())
            .andReturn();
    }

    private String orderId(MvcResult result) throws Exception {
        var matcher = ORDER_ID.matcher(result.getResponse().getContentAsString());
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    @Test
    void everyRouteRequiresACustomerToken() throws Exception {
        var vendorToken = tokenFor(ActorType.VENDOR_STAFF);
        var id = UUID.randomUUID();
        var body = "{" + ONE_OFF + "}";

        mockMvc.perform(post(QUOTE).contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(QUOTE).header("Authorization", vendorToken).contentType(MediaType.APPLICATION_JSON).content(body))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS).contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS).header("Authorization", vendorToken).contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(ORDERS + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS + "/" + id + "/cancel")).andExpect(status().isUnauthorized());
        mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
    }

    @Test
    void theQuoteShowsTheSubtotalFeeCommissionAndTotal() throws Exception {
        fillCart(customerToken, 2);

        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.subtotal.currency").value("XOF"))
            .andExpect(jsonPath("$.commission.amountMinorUnits").value(750))
            .andExpect(jsonPath("$.deliveryFee.amountMinorUnits").isNumber())
            .andExpect(jsonPath("$.total.amountMinorUnits").isNumber())
            .andExpect(jsonPath("$.distanceMeters").isNumber())
            .andExpect(jsonPath("$.canOrder").value(true))
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void theCommissionIsFifteenPercentOfTheFoodWhateverTheCustomerOrders() throws Exception {
        assertThat(serviceFeeFor(2)).isEqualTo(750);
        assertThat(serviceFeeFor(10)).isEqualTo(3750);
    }

    private long serviceFeeFor(int quantity) throws Exception {
        mockMvc.perform(delete(CART)
            .header("Authorization", customerToken));
        fillCart(customerToken, quantity);
        var body = mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        var matcher = java.util.regex.Pattern.compile("\"commission\":\\{\"amountMinorUnits\":(\\d+)").matcher(body);
        assertThat(matcher.find()).isTrue();
        return Long.parseLong(matcher.group(1));
    }

    @Test
    void theDriverFeeIsNeverShownToTheCustomer() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.driverFee").doesNotExist());

        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(jsonPath("$.driverFee").doesNotExist());
    }

    @Test
    void aQuoteForAnEmptyCartCannotBeOrdered() throws Exception {
        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{" + ONE_OFF + "}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.canOrder").value(false))
            .andExpect(jsonPath("$.cannotOrderReason").value("EMPTY_CART"))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(0));
    }

    @Test
    void placingReturns201WithTheOrderAndTheCartIsConverted() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.reference").value(matchesPattern("AMS-[A-Z2-9]{8}")))
            .andExpect(jsonPath("$.status").value("PENDING_PAYMENT"))
            .andExpect(jsonPath("$.business.displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.location.name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.delivery.landmark").value("blue gate near Total"))
            .andExpect(jsonPath("$.lines.length()").value(1))
            .andExpect(jsonPath("$.lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.lines[0].quantity").value(2))
            .andExpect(jsonPath("$.lines[0].lineTotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.commission.amountMinorUnits").value(750))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(total))
            .andExpect(jsonPath("$.placedAt").exists())
            .andExpect(jsonPath("$.paidAt").doesNotExist())
            .andExpect(jsonPath("$.cancelledAt").doesNotExist())
            .andExpect(jsonPath("$.customerId").doesNotExist());

        mockMvc.perform(get(CART).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(0));
    }

    @Test
    void aStaleTotalIsAConflictWithTheFreshAmounts() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        seed.setProductPrice(riz, 3000);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("TOTAL_CHANGED"))
            .andExpect(jsonPath("$.subtotal").value(6000))
            .andExpect(jsonPath("$.total").isNumber())
            .andExpect(jsonPath("$.currency").value("XOF"));
        mockMvc.perform(get(CART).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(1));
        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void placingWithAnEmptyCartOrAClosedRestaurantIsUnprocessable() throws Exception {
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, 1000)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("DOMAIN_RULE_VIOLATED"))
            .andExpect(jsonPath("$.detail").value(containsString("EMPTY_CART")));

        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        seed.setLocationStatus(location, "CLOSED");
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, total)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.detail").value(containsString("LOCATION_CLOSED")));
    }

    @Test
    void anAddressOutsideTheRadiusIsUnprocessable() throws Exception {
        fillCart(customerToken, 2);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(placeBody(
                    "\"latitude\":13.2,\"longitude\":-8.0029,\"landmark\":\"far away place\","
                        + "\"recipientName\":\"Awa Traore\",\"recipientPhone\":\"+22370000000\"",
                    1000)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.detail").value(containsString("OUTSIDE_DELIVERY_AREA")));
    }

    @Test
    void invalidRequestBodiesAreBadRequests() throws Exception {
        fillCart(customerToken, 2);
        var bad = new String[] {
            "{\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"ab\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"latitude\":91,\"longitude\":-8.0029,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"latitude\":12.6968,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{\"addressId\":\"%s\",\"latitude\":12.6968,\"longitude\":-8.0029,\"landmark\":\"blue gate\",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}".formatted(UUID.randomUUID()),
            "{\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"XOF\"}}",
            "{" + ONE_OFF + "}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":-5,\"currency\":\"XOF\"}}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"EUR-X\"}}",
            "{" + ONE_OFF + ",\"expectedTotal\":{\"currency\":\"XOF\"}}",
            "{not json"
        };

        for (var json : bad) {
            mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isBadRequest());
        }
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken).contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest());
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"EUR-X\"}}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.detail").value(not(containsString("com.amansi"))));
        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{" + ONE_OFF + ",\"expectedTotal\":{\"amountMinorUnits\":1000,\"currency\":\"\"}}"))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void aForeignOrMissingSavedAddressIsNotFound() throws Exception {
        fillCart(customerToken, 2);

        mockMvc.perform(post(QUOTE).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(
                    "{\"addressId\":\"%s\",\"recipientName\":\"Awa Traore\",\"recipientPhone\":\"+22370000000\"}"
                        .formatted(UUID.randomUUID())))
            .andExpect(status().isNotFound());
    }

    @Test
    void bodyFieldsThatAreNotPartOfTheRequestAreIgnored() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        var json = "{%s,\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"},\"customerId\":\"%s\",\"status\":\"CANCELLED\",\"total\":{\"amountMinorUnits\":1,\"currency\":\"XOF\"}}"
            .formatted(ONE_OFF, total, UUID.randomUUID());

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.status").value("PENDING_PAYMENT"))
            .andExpect(jsonPath("$.total.amountMinorUnits").value(total));
        mockMvc.perform(get(ORDERS).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void ordersAreListedReadAndCancelledByTheirOwner() throws Exception {
        fillCart(customerToken, 2);
        var first = orderId(place(customerToken, quotedTotal(customerToken)));
        seed.setOrderPlacedAt(UUID.fromString(first), Instant.parse("2026-09-26T11:00:00Z"));
        fillCart(customerToken, 2);
        var second = orderId(place(customerToken, quotedTotal(customerToken)));

        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items.length()").value(2))
            .andExpect(jsonPath("$.items[0].id").value(second))
            .andExpect(jsonPath("$.items[1].id").value(first));
        mockMvc.perform(get(ORDERS).param("size", "1").header("Authorization", customerToken))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.size").value(1))
            .andExpect(jsonPath("$.total").value(2));
        mockMvc.perform(get(ORDERS).param("size", "1000").header("Authorization", customerToken))
            .andExpect(jsonPath("$.size").value(50));
        mockMvc.perform(get(ORDERS + "/" + first).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(first))
            .andExpect(jsonPath("$.lines.length()").value(1));

        mockMvc.perform(post(ORDERS + "/" + first + "/cancel").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.cancelledAt").exists());
        mockMvc.perform(post(ORDERS + "/" + first + "/cancel").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));
    }

    @Test
    void aPaidOrderShowsWhenItWasPaid() throws Exception {
        fillCart(customerToken, 2);
        var id = orderId(place(customerToken, quotedTotal(customerToken)));
        seed.markOrderPaid(UUID.fromString(id), Instant.parse("2026-09-26T12:00:00Z"));

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PLACED"))
            .andExpect(jsonPath("$.paidAt").value("2026-09-26T12:00:00Z"));
    }

    @Test
    void invalidPagingIsABadRequest() throws Exception {
        mockMvc.perform(get(ORDERS).param("page", "-1").header("Authorization", customerToken)).andExpect(status().isBadRequest());
        mockMvc.perform(get(ORDERS).param("size", "0").header("Authorization", customerToken)).andExpect(status().isBadRequest());
    }

    @Test
    void aForeignOrderAndAMissingOrderGetTheSameNotFound() throws Exception {
        fillCart(customerToken, 2);
        var mine = orderId(place(customerToken, quotedTotal(customerToken)));
        var missing = UUID.randomUUID().toString();

        for (var id : new String[] {mine, missing}) {
            mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", otherCustomerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }
        mockMvc.perform(get(ORDERS + "/" + mine).header("Authorization", customerToken))
            .andExpect(jsonPath("$.status").value("PENDING_PAYMENT"));
    }

    private UUID seedOrderFor(UUID owner, String status) {
        var id = seed.orderWithTotal(owner, business, location, "AMS-" + UUID.randomUUID().toString().substring(0, 8),
            "PENDING_PAYMENT", 6890, Instant.now());
        seed.orderLine(id, business, riz, 1, 2500);
        seed.markOrderPaid(id, Instant.now());
        seed.setOrderStatus(id, status);
        return id;
    }

    @Test
    void aFinishedOrderCanBeRemovedFromTheCustomersListButStillComesWithInvoices() throws Exception {
        var delivered = seedOrderFor(customerId, "DELIVERED");
        var cancelled = seedOrderFor(customerId, "CANCELLED");
        var rejected = seedOrderFor(customerId, "REJECTED");

        for (var id : new UUID[] {delivered, cancelled}) {
            mockMvc.perform(delete(ORDERS + "/" + id).header("Authorization", customerToken))
                .andExpect(status().isNoContent());
        }
        mockMvc.perform(delete(ORDERS + "/" + delivered).header("Authorization", customerToken))
            .andExpect(status().isNoContent());

        mockMvc.perform(get(ORDERS).header("Authorization", customerToken))
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].id").value(rejected.toString()));
        mockMvc.perform(get(ORDERS).param("includeRemoved", "true").header("Authorization", customerToken))
            .andExpect(jsonPath("$.total").value(3));
        mockMvc.perform(get(ORDERS + "/" + delivered).header("Authorization", customerToken))
            .andExpect(status().isOk());
    }

    @Test
    void anOrderStillInProgressCannotBeRemoved() throws Exception {
        for (var status : new String[] {"PENDING_PAYMENT", "PLACED", "ACCEPTED", "PREPARING", "READY_FOR_PICKUP"}) {
            var id = seedOrderFor(customerId, status);

            mockMvc.perform(delete(ORDERS + "/" + id).header("Authorization", customerToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ORDER_NOT_REMOVABLE"))
                .andExpect(jsonPath("$.status").value(409))
                .andExpect(jsonPath("$.currentStatus").value(status));
        }
    }

    @Test
    void nobodyCanRemoveAnotherCustomersOrderAndAMissingOrderIsNotFound() throws Exception {
        var foreign = seedOrderFor(UUID.randomUUID(), "DELIVERED");

        mockMvc.perform(delete(ORDERS + "/" + foreign).header("Authorization", customerToken))
            .andExpect(status().isNotFound());
        mockMvc.perform(delete(ORDERS + "/" + UUID.randomUUID()).header("Authorization", customerToken))
            .andExpect(status().isNotFound());
        mockMvc.perform(delete(ORDERS + "/" + foreign)).andExpect(status().isUnauthorized());
    }

    @Test
    void aRejectedOrderShowsItsStatusAndReasonToTheCustomer() throws Exception {
        var id = seedOrderFor(customerId, "REJECTED");
        seed.setOrderStatusReason(id, "closed early");

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("REJECTED"))
            .andExpect(jsonPath("$.statusReason").value("closed early"));
    }

    @Test
    void aVendorCancelledOrderShowsItsReason() throws Exception {
        var id = seedOrderFor(customerId, "CANCELLED");
        seed.setOrderStatusReason(id, "out of rice");

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.statusReason").value("out of rice"));
    }

    @Test
    void theCustomerCannotCancelAnOrderThatIsClosedOrDelivered() throws Exception {
        for (var status : List.of("REJECTED", "CANCELLED", "DELIVERED")) {
            var id = seedOrderFor(customerId, status);

            mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
                .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
            assertThat(seed.orderStatus(id)).isEqualTo(status);
        }
    }

    @Test
    void thePlacedOrderCanStillBeCancelledByTheCustomer() throws Exception {
        var id = seedOrderFor(customerId, "PLACED");

        mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
            .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("CANCELLED"));
    }

    @Test
    void theAcceptedTimestampIsExposedAndTheOtherVendorTimestampsAreNot() throws Exception {
        var id = seedOrderFor(customerId, "ACCEPTED");
        seed.setOrderAcceptedAt(id, Instant.parse("2026-09-26T12:30:00Z"));

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.acceptedAt").value("2026-09-26T12:30:00Z"))
            .andExpect(jsonPath("$.preparingAt").doesNotExist())
            .andExpect(jsonPath("$.readyAt").doesNotExist())
            .andExpect(jsonPath("$.rejectedAt").doesNotExist())
            .andExpect(jsonPath("$.statusReason").doesNotExist());
    }

    @Test
    void anOrderCarriesTheDishPictureAndTheRestaurantLogoItWasPlacedWith() throws Exception {
        seed.image(business, riz, "https://img.test/riz.png", 0);
        fillCart(customerToken, 2);

        var placed = place(customerToken, quotedTotal(customerToken));
        var id = orderId(placed);
        seed.image(business, riz, "https://img.test/changed.png", 0);

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.business.logoUrl").value("https://img.test/logo.png"))
            .andExpect(jsonPath("$.lines[0].imageUrl").value("https://img.test/riz.png"));
    }

    @Test
    void aDishWithoutPicturesHasNoImageOnTheOrder() throws Exception {
        fillCart(customerToken, 2);

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(ONE_OFF, quotedTotal(customerToken))))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.lines[0].imageUrl").doesNotExist());
    }

    @Test
    void anUnpaidOrderSaysWhenPaymentMustBeDoneAndAPaidOneDoesNot() throws Exception {
        fillCart(customerToken, 2);
        var id = orderId(place(customerToken, quotedTotal(customerToken)));

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.paymentDeadline").value("2026-09-26T12:15:00Z"));

        seed.markOrderPaid(UUID.fromString(id), Instant.parse("2026-09-26T12:01:00Z"));

        mockMvc.perform(get(ORDERS + "/" + id).header("Authorization", customerToken))
            .andExpect(jsonPath("$.paymentDeadline").doesNotExist());
    }

    @Test
    void aCancelledUnpaidOrderHasNoPaymentDeadline() throws Exception {
        fillCart(customerToken, 2);
        var id = orderId(place(customerToken, quotedTotal(customerToken)));

        mockMvc.perform(post(ORDERS + "/" + id + "/cancel").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"reason\":\"changed my mind\"}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.paymentDeadline").doesNotExist());
    }

    @Test
    void theOrderNoteIsKeptOnTheOrder() throws Exception {
        fillCart(customerToken, 2);
        var withNote = ONE_OFF + ",\"deliveryNote\":\"Sans piment, merci\"";

        mockMvc.perform(post(ORDERS).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(placeBody(withNote, quotedTotal(customerToken))))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.delivery.note").value("Sans piment, merci"));
    }

    private static String repeatableBody(String address, long total, UUID requestId) {
        return "{%s,\"requestId\":\"%s\",\"expectedTotal\":{\"amountMinorUnits\":%d,\"currency\":\"XOF\"}}"
            .formatted(address, requestId, total);
    }

    private MockHttpServletRequestBuilder repeatable(String token, String address, long total, UUID requestId) {
        return post(ORDERS).header("Authorization", token)
            .contentType(MediaType.APPLICATION_JSON).content(repeatableBody(address, total, requestId));
    }

    private void expectOrders(String token, int count) throws Exception {
        mockMvc.perform(get(ORDERS).header("Authorization", token)).andExpect(jsonPath("$.total").value(count));
    }

    @Test
    void anOrderSentAgainAfterALostAnswerIsTheSameOrder() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        var requestId = UUID.randomUUID();
        var first = orderId(mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId))
            .andExpect(status().isCreated()).andReturn());

        mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.id").value(first))
            .andExpect(jsonPath("$.status").value("PENDING_PAYMENT"))
            .andExpect(jsonPath("$.lines.length()").value(1));

        expectOrders(customerToken, 1);
    }

    @Test
    void theSameOrderSentManyTimesAtTheSameMomentIsOneOrderAndOneAnswer() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        var requestId = UUID.randomUUID();
        var start = new CountDownLatch(1);
        var answers = new ArrayList<Future<String>>();
        try (var pool = Executors.newFixedThreadPool(8)) {
            for (int i = 0; i < 8; i++) {
                answers.add(pool.submit(() -> {
                    start.await();
                    return orderId(mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId))
                        .andExpect(status().isCreated()).andReturn());
                }));
            }
            start.countDown();
            var ids = new HashSet<String>();
            for (var answer : answers) {
                ids.add(answer.get(60, TimeUnit.SECONDS));
            }
            assertThat(ids).hasSize(1);
        }

        expectOrders(customerToken, 1);
    }

    @Test
    void theSameRequestWithAnotherTotalOrAddressIsRefusedAndKeepsTheFirstOrder() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        var requestId = UUID.randomUUID();
        mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId)).andExpect(status().isCreated());

        for (var changed : List.of(
                repeatable(customerToken, ONE_OFF, total + 1, requestId),
                repeatable(customerToken, ONE_OFF.replace("blue gate", "red gate"), total, requestId))) {
            mockMvc.perform(changed)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("REQUEST_ALREADY_USED"));
        }

        expectOrders(customerToken, 1);
    }

    @Test
    void aRefusedOrderStoresNothingSoTheSameRequestCanBeCorrected() throws Exception {
        fillCart(customerToken, 2);
        var total = quotedTotal(customerToken);
        var requestId = UUID.randomUUID();

        mockMvc.perform(repeatable(customerToken, ONE_OFF, total - 1, requestId))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("TOTAL_CHANGED"));
        mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId)).andExpect(status().isCreated());

        expectOrders(customerToken, 1);
    }

    @Test
    void anotherCustomerUsingTheSameRequestNeverSeesTheFirstOrder() throws Exception {
        fillCart(customerToken, 2);
        var requestId = UUID.randomUUID();
        var total = quotedTotal(customerToken);
        var first = orderId(mockMvc.perform(repeatable(customerToken, ONE_OFF, total, requestId))
            .andExpect(status().isCreated()).andReturn());

        mockMvc.perform(repeatable(otherCustomerToken, ONE_OFF, total, requestId))
            .andExpect(status().isUnprocessableEntity());

        fillCart(otherCustomerToken, 2);
        var second = orderId(mockMvc.perform(repeatable(otherCustomerToken, ONE_OFF, total, requestId))
            .andExpect(status().isCreated()).andReturn());
        assertThat(second).isNotEqualTo(first);
    }
}
