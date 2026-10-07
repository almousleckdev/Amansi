package com.amansi.cartordering.interfaces;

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
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.notNullValue;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class VendorOrderControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOON = Instant.parse("2026-09-26T12:00:00Z");
    private static final String BASE = "/api/v1/vendor/orders";
    private static final String ACCEPT_BODY = "{\"preparationMinutes\":20}";
    private static final Set<String> ORDER_KEYS = Set.of(
        "id", "reference", "status", "statusReason", "location", "delivery", "lines", "subtotal", "discount", "vendorFundedDiscount",
        "discounts", "placedAt",
        "paidAt", "acceptedAt", "preparingAt", "readyAt", "deliveredAt", "rejectedAt", "cancelledAt", "respondBy",
        "preparationMinutes", "expediteRequestedAt", "customer");
    private static final Set<String> LOCATION_KEYS = Set.of("id", "name");
    private static final Set<String> DELIVERY_KEYS = Set.of(
        "label", "recipientName", "recipientPhone", "landmark", "street", "neighborhood", "city",
        "buildingDetails", "note");
    private static final Set<String> LINE_KEYS = Set.of("productName", "imageUrl", "options", "quantity", "unitPrice", "lineTotal");
    private static final Set<String> OPTION_KEYS = Set.of("name");
    private static final Set<String> MONEY_KEYS = Set.of("amountMinorUnits", "currency");

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOON, ZoneOffset.UTC);
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID businessA;
    UUID businessB;
    UUID locationA;
    UUID locationB;
    UUID productA;
    UUID productB;
    UUID optionA;
    UUID optionB;
    String tokenA;

    private String tokenOf(UUID staffAccountId) {
        return "Bearer " + tokenService.issueAccessToken(
            staffAccountId, ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        businessA = seed.business("Chez Awa", "ACTIVE");
        businessB = seed.business("Chez Bakary", "ACTIVE");
        locationA = seed.location(businessA, "Awa Hamdallaye", 12.64, -8.0, "OPEN", 5000);
        locationB = seed.location(businessB, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(locationA, businessA, "08:00", "22:00");
        seed.hoursEveryDay(locationB, businessB, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        productA = seed.product(businessA, category, "Riz gras", 2500, "ACTIVE");
        productB = seed.product(businessB, category, "Riz gras", 2500, "ACTIVE");
        optionA = seed.option(businessA, seed.optionGroup(businessA, productA, "Size", true, 1, 1, 1), "Large", 500, 1);
        optionB = seed.option(businessB, seed.optionGroup(businessB, productB, "Size", true, 1, 1, 1), "Large", 500, 1);
        tokenA = tokenOf(seed.staffAccount(businessA, "OWNER"));
    }

    private UUID paidOrder(UUID business, String reference, String status) {
        return paidOrderAt(business, reference, status, NOON);
    }

    private UUID paidOrderAt(UUID business, String reference, String status, Instant placedAt) {
        var isA = business.equals(businessA);
        var id = seed.orderWithTotal(
            UUID.randomUUID(), business, isA ? locationA : locationB, reference, "PENDING_PAYMENT", 6890, placedAt);
        var line = seed.orderLine(id, business, isA ? productA : productB, 2, 3000);
        seed.orderLineOption(line, business, isA ? optionA : optionB);
        seed.markOrderPaid(id, placedAt.minusSeconds(60));
        if (!status.equals("PLACED")) {
            seed.setOrderStatus(id, status);
        }
        return id;
    }

    private static void assertExactKeys(JsonNode node, Set<String> allowedKeys) {
        assertThat(node.isObject()).isTrue();
        assertThat(new TreeSet<>(node.propertyNames())).containsExactlyInAnyOrderElementsOf(allowedKeys);
    }

    private static void assertVendorOrderShape(JsonNode order) {
        assertExactKeys(order, ORDER_KEYS);
        assertExactKeys(order.get("location"), LOCATION_KEYS);
        assertExactKeys(order.get("delivery"), DELIVERY_KEYS);
        assertExactKeys(order.get("subtotal"), MONEY_KEYS);
        var lines = order.get("lines");
        assertThat(lines.isArray()).isTrue();
        assertThat(lines.size()).isPositive();
        for (var line : lines) {
            assertExactKeys(line, LINE_KEYS);
            assertExactKeys(line.get("unitPrice"), MONEY_KEYS);
            assertExactKeys(line.get("lineTotal"), MONEY_KEYS);
            var options = line.get("options");
            assertThat(options.isArray()).isTrue();
            assertThat(options.size()).isPositive();
            for (var option : options) {
                assertExactKeys(option, OPTION_KEYS);
            }
        }
    }

    private static void assertShowsContactAndAddressButNoRawLocationOrCommission(String body) {
        assertThat(body).doesNotContain("customerId").doesNotContain("latitude").doesNotContain("longitude")
            .doesNotContain("commission");
        assertThat(body).contains("recipientName").contains("recipientPhone").contains("Awa Traore")
            .contains("+22370000000").contains("landmark");
    }

    private static String reasonBody(String reason) {
        return "{\"reason\":\"%s\"}".formatted(reason);
    }

    @Test
    void everyRouteRequiresAVendorToken() throws Exception {
        var id = UUID.randomUUID();
        var customerToken = "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        var reason = "{\"reason\":\"closed\"}";

        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/counts")).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/counts").header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/" + id)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE + "/" + id).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        for (var action : List.of("accept", "prepare", "ready")) {
            mockMvc.perform(post(BASE + "/" + id + "/" + action)).andExpect(status().isUnauthorized());
            mockMvc.perform(post(BASE + "/" + id + "/" + action).header("Authorization", customerToken)).andExpect(status().isUnauthorized());
        }
        for (var action : List.of("reject", "cancel")) {
            mockMvc.perform(post(BASE + "/" + id + "/" + action).contentType(MediaType.APPLICATION_JSON).content(reason)).andExpect(status().isUnauthorized());
            mockMvc.perform(post(BASE + "/" + id + "/" + action).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(reason)).andExpect(status().isUnauthorized());
        }
    }

    @Test
    void theListShowsOnlyPaidOrdersOfTheBusinessWithTheExactFieldSet() throws Exception {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");
        paidOrder(businessB, "AMS-BBBBBBBB", "PLACED");
        seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-CCCCCCCC", "PENDING_PAYMENT", 6890, NOON);

        var body = mockMvc.perform(get(BASE).header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.items[0].id").value(id.toString()))
            .andExpect(jsonPath("$.items[0].reference").value("AMS-AAAAAAAA"))
            .andExpect(jsonPath("$.items[0].status").value("PLACED"))
            .andExpect(jsonPath("$.items[0].location.name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.items[0].delivery.recipientName").value("Awa Traore"))
            .andExpect(jsonPath("$.items[0].delivery.recipientPhone").value("+22370000000"))
            .andExpect(jsonPath("$.items[0].delivery.landmark").value("blue gate"))
            .andExpect(jsonPath("$.items[0].lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.items[0].lines[0].options[0].name").value("Large"))
            .andExpect(jsonPath("$.items[0].subtotal.amountMinorUnits").value(5000))
            .andExpect(jsonPath("$.items[0].respondBy").exists())
            .andReturn().getResponse().getContentAsString();

        assertVendorOrderShape(new ObjectMapper().readTree(body).get("items").get(0));
        assertShowsContactAndAddressButNoRawLocationOrCommission(body);

        var detail = mockMvc.perform(get(BASE + "/" + id).header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        assertVendorOrderShape(new ObjectMapper().readTree(detail));
        assertShowsContactAndAddressButNoRawLocationOrCommission(detail);

        var accepted = mockMvc.perform(post(BASE + "/" + id + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
            .andExpect(status().isOk())
            .andReturn().getResponse().getContentAsString();
        assertVendorOrderShape(new ObjectMapper().readTree(accepted));
        assertShowsContactAndAddressButNoRawLocationOrCommission(accepted);
    }

    @Test
    void statusFilterSortAndPagingWork() throws Exception {
        var oldest = paidOrderAt(businessA, "AMS-AAAAAAAA", "PLACED", NOON.minusSeconds(3 * 3600));
        var middle = paidOrderAt(businessA, "AMS-BBBBBBBB", "PLACED", NOON.minusSeconds(2 * 3600));
        var newest = paidOrderAt(businessA, "AMS-CCCCCCCC", "PLACED", NOON.minusSeconds(3600));
        paidOrder(businessA, "AMS-DDDDDDDD", "ACCEPTED");
        paidOrder(businessA, "AMS-EEEEEEEE", "PREPARING");
        paidOrder(businessA, "AMS-FFFFFFFF", "READY_FOR_PICKUP");

        mockMvc.perform(get(BASE).param("status", "PLACED").param("sort", "oldest").param("size", "1")
                .header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(3))
            .andExpect(jsonPath("$.size").value(1))
            .andExpect(jsonPath("$.items.length()").value(1))
            .andExpect(jsonPath("$.items[0].id").value(oldest.toString()));
        mockMvc.perform(get(BASE).param("status", "PLACED").param("sort", "oldest").param("size", "1").param("page", "1")
                .header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.page").value(1))
            .andExpect(jsonPath("$.items[0].id").value(middle.toString()));
        mockMvc.perform(get(BASE).param("status", "PLACED").header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].id").value(newest.toString()))
            .andExpect(jsonPath("$.items[2].id").value(oldest.toString()));
        mockMvc.perform(get(BASE).param("status", "ACCEPTED,PREPARING").header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(2))
            .andExpect(jsonPath("$.items.length()").value(2))
            .andExpect(jsonPath("$.items[?(@.status == 'PLACED')]").isEmpty())
            .andExpect(jsonPath("$.items[?(@.status == 'READY_FOR_PICKUP')]").isEmpty());
        mockMvc.perform(get(BASE).header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(6));
    }

    @Test
    void badFiltersAreBadRequests() throws Exception {
        mockMvc.perform(get(BASE).param("status", "PENDING_PAYMENT").header("Authorization", tokenA)).andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).param("status", "NOPE").header("Authorization", tokenA)).andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).param("status", "PLACED,NOPE").header("Authorization", tokenA)).andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).param("sort", "sideways").header("Authorization", tokenA)).andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).param("page", "-1").header("Authorization", tokenA)).andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).param("size", "0").header("Authorization", tokenA)).andExpect(status().isBadRequest());
    }

    @Test
    void countsHaveEveryPaidStatusAndNeverUnpaid() throws Exception {
        paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");
        paidOrder(businessA, "AMS-BBBBBBBB", "PLACED");
        paidOrder(businessA, "AMS-CCCCCCCC", "ACCEPTED");
        paidOrder(businessA, "AMS-DDDDDDDD", "READY_FOR_PICKUP");
        paidOrder(businessA, "AMS-EEEEEEEE", "REJECTED");
        paidOrder(businessA, "AMS-FFFFFFFF", "CANCELLED");
        paidOrder(businessA, "AMS-GGGGGGGG", "CANCELLED");
        paidOrder(businessB, "AMS-HHHHHHHH", "PLACED");
        seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-IIIIIIII", "PENDING_PAYMENT", 6890, NOON);

        mockMvc.perform(get(BASE + "/counts").header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.length()").value(7))
            .andExpect(jsonPath("$.DELIVERED").value(0))
            .andExpect(jsonPath("$.PLACED").value(2))
            .andExpect(jsonPath("$.ACCEPTED").value(1))
            .andExpect(jsonPath("$.PREPARING").value(0))
            .andExpect(jsonPath("$.READY_FOR_PICKUP").value(1))
            .andExpect(jsonPath("$.REJECTED").value(1))
            .andExpect(jsonPath("$.CANCELLED").value(2))
            .andExpect(jsonPath("$.PENDING_PAYMENT").doesNotExist());
    }

    @Test
    void getReturnsOneOrder() throws Exception {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");

        mockMvc.perform(get(BASE + "/" + id).header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.id").value(id.toString()))
            .andExpect(jsonPath("$.reference").value("AMS-AAAAAAAA"))
            .andExpect(jsonPath("$.status").value("PLACED"))
            .andExpect(jsonPath("$.location.id").value(locationA.toString()))
            .andExpect(jsonPath("$.lines[0].quantity").value(2))
            .andExpect(jsonPath("$.lines[0].unitPrice.amountMinorUnits").value(3000))
            .andExpect(jsonPath("$.lines[0].lineTotal.amountMinorUnits").value(6000))
            .andExpect(jsonPath("$.respondBy").value(notNullValue()));
    }

    @Test
    void foreignUnpaidAndMissingOrdersGetTheIdenticalNotFound() throws Exception {
        var foreign = paidOrder(businessB, "AMS-BBBBBBBB", "PLACED");
        var unpaid = seed.orderWithTotal(UUID.randomUUID(), businessA, locationA, "AMS-CCCCCCCC", "PENDING_PAYMENT", 6890, NOON);
        var missing = UUID.randomUUID();
        String detail = null;

        for (var id : List.of(foreign, unpaid, missing)) {
            var body = mockMvc.perform(get(BASE + "/" + id).header("Authorization", tokenA))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"))
                .andReturn().getResponse().getContentAsString();
            var current = new ObjectMapper().readTree(body).get("detail").asString();
            detail = detail == null ? current : detail;
            assertThat(current).isEqualTo(detail);
            mockMvc.perform(post(BASE + "/" + id + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(post(BASE + "/" + id + "/reject").header("Authorization", tokenA)
                    .contentType(MediaType.APPLICATION_JSON).content(reasonBody("closed")))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }
        assertThat(seed.orderStatus(foreign)).isEqualTo("PLACED");
    }

    @Test
    void acceptingNeedsAPreparationTimeInsideTheAllowedRange() throws Exception {
        var id = paidOrder(businessA, "AMS-CCCCCCCC", "PLACED");

        for (var body : List.of("{}", "{\"preparationMinutes\":4}", "{\"preparationMinutes\":121}")) {
            mockMvc.perform(post(BASE + "/" + id + "/accept").header("Authorization", tokenA)
                    .contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest());
        }
        assertThat(seed.orderStatus(id)).isEqualTo("PLACED");
    }

    @Test
    void theActionsMoveTheOrderAndReturnIt() throws Exception {
        var id = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");

        mockMvc.perform(post(BASE + "/" + id + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("ACCEPTED"))
            .andExpect(jsonPath("$.acceptedAt").value(notNullValue()))
            .andExpect(jsonPath("$.preparationMinutes").value(20))
            .andExpect(jsonPath("$.respondBy").value(nullValue()));
        mockMvc.perform(post(BASE + "/" + id + "/prepare").header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PREPARING"))
            .andExpect(jsonPath("$.preparingAt").value(notNullValue()));
        mockMvc.perform(post(BASE + "/" + id + "/ready").header("Authorization", tokenA))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("READY_FOR_PICKUP"))
            .andExpect(jsonPath("$.readyAt").value(notNullValue()))
            .andExpect(jsonPath("$.acceptedAt").value(notNullValue()))
            .andExpect(jsonPath("$.preparingAt").value(notNullValue()));
        assertThat(seed.orderStatus(id)).isEqualTo("READY_FOR_PICKUP");
    }

    @Test
    void rejectAndCancelNeedAReason() throws Exception {
        var toReject = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");
        var toCancel = paidOrder(businessA, "AMS-BBBBBBBB", "ACCEPTED");
        var tooLong = "x".repeat(201);

        for (var target : List.of(BASE + "/" + toReject + "/reject", BASE + "/" + toCancel + "/cancel")) {
            mockMvc.perform(post(target).header("Authorization", tokenA)).andExpect(status().isBadRequest());
            mockMvc.perform(post(target).header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content("{}")).andExpect(status().isBadRequest());
            mockMvc.perform(post(target).header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(reasonBody("   "))).andExpect(status().isBadRequest());
            mockMvc.perform(post(target).header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(reasonBody(tooLong))).andExpect(status().isBadRequest());
        }
        assertThat(seed.orderStatus(toReject)).isEqualTo("PLACED");
        assertThat(seed.orderStatus(toCancel)).isEqualTo("ACCEPTED");

        mockMvc.perform(post(BASE + "/" + toReject + "/reject").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(reasonBody("  closed early  ")))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("REJECTED"))
            .andExpect(jsonPath("$.statusReason").value("closed early"))
            .andExpect(jsonPath("$.rejectedAt").value(notNullValue()));
        mockMvc.perform(post(BASE + "/" + toCancel + "/cancel").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(reasonBody("  out of rice  ")))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CANCELLED"))
            .andExpect(jsonPath("$.statusReason").value("out of rice"))
            .andExpect(jsonPath("$.cancelledAt").value(notNullValue()));
    }

    @Test
    void invalidTransitionsAre409() throws Exception {
        var placed = paidOrder(businessA, "AMS-AAAAAAAA", "PLACED");
        var accepted = paidOrder(businessA, "AMS-BBBBBBBB", "ACCEPTED");

        mockMvc.perform(post(BASE + "/" + placed + "/prepare").header("Authorization", tokenA))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
        mockMvc.perform(post(BASE + "/" + placed + "/cancel").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(reasonBody("closed")))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
        mockMvc.perform(post(BASE + "/" + accepted + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
        mockMvc.perform(post(BASE + "/" + placed + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY)).andExpect(status().isOk());
        mockMvc.perform(post(BASE + "/" + placed + "/accept").header("Authorization", tokenA)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONFLICT"));
    }

    @Test
    void everyRoleCanAct() throws Exception {
        var tokens = List.of(tokenA, tokenOf(seed.staffAccount(businessA, "MANAGER")), tokenOf(seed.staffAccount(businessA, "STAFF")));
        for (var token : tokens) {
            var id = paidOrder(businessA, "AMS-" + tokens.indexOf(token) + "AAAAAAA", "PLACED");

            mockMvc.perform(post(BASE + "/" + id + "/accept").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(ACCEPT_BODY))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ACCEPTED"));
        }
    }
}
