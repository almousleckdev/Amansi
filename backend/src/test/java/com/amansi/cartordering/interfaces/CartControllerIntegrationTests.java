package com.amansi.cartordering.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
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
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Arrays;
import java.util.UUID;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CartControllerIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
        }
    }

    private static final String BASE = "/api/v1/customer/cart";
    private static final Pattern LINE_ID = Pattern.compile("\"lines\"\\s*:\\s*\\[\\s*\\{\\s*\"id\"\\s*:\\s*\"([0-9a-f-]{36})\"");

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    String customerToken;
    String otherCustomerToken;
    UUID business;
    UUID location;
    UUID category;
    UUID riz;
    UUID regular;
    UUID large;

    private String tokenFor(ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerToken = tokenFor(ActorType.CUSTOMER);
        otherCustomerToken = tokenFor(ActorType.CUSTOMER);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        category = seed.category("Mains", "ACTIVE");
        riz = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        var size = seed.optionGroup(business, riz, "Size", true, 1, 1, 1);
        regular = seed.option(business, size, "Regular", 0, 1);
        large = seed.option(business, size, "Large", 500, 2);
    }

    private static String ids(UUID... ids) {
        return Arrays.stream(ids).map(id -> "\"" + id + "\"").collect(Collectors.joining(",", "[", "]"));
    }

    private static String addBody(UUID location, UUID product, String optionIds, int quantity) {
        return """
            {"locationId":"%s","productId":"%s","optionIds":%s,"quantity":%d}
            """.formatted(location, product, optionIds, quantity);
    }

    private MvcResult addRizWith(String token, UUID option, int quantity) throws Exception {
        return mockMvc.perform(post(BASE + "/items").header("Authorization", token)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(location, riz, ids(option), quantity)))
            .andExpect(status().isCreated())
            .andReturn();
    }

    private String firstLineId(MvcResult result) throws Exception {
        var matcher = LINE_ID.matcher(result.getResponse().getContentAsString());
        assertThat(matcher.find()).isTrue();
        return matcher.group(1);
    }

    @Test
    void everyRouteRequiresACustomerToken() throws Exception {
        var vendorToken = tokenFor(ActorType.VENDOR_STAFF);
        var line = UUID.randomUUID();

        mockMvc.perform(get(BASE)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(BASE).header("Authorization", vendorToken)).andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/items").contentType(MediaType.APPLICATION_JSON).content(addBody(location, riz, ids(regular), 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(post(BASE + "/items").header("Authorization", vendorToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(location, riz, ids(regular), 1)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(put(BASE + "/items/" + line).contentType(MediaType.APPLICATION_JSON).content("{\"quantity\":2}"))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE + "/items/" + line)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(BASE)).andExpect(status().isUnauthorized());
    }

    @Test
    void anEmptyCartHasNoLinesAndCannotBeOrdered() throws Exception {
        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.lines.length()").value(0))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(0))
            .andExpect(jsonPath("$.subtotal.currency").value("XOF"))
            .andExpect(jsonPath("$.canOrder").value(false))
            .andExpect(jsonPath("$.cannotOrderReason").value("EMPTY_CART"));
    }

    @Test
    void addingAnItemReturns201WithTheCartView() throws Exception {
        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(location, riz, ids(large), 2)))
            .andExpect(status().isCreated())
            .andExpect(jsonPath("$.location.id").value(location.toString()))
            .andExpect(jsonPath("$.location.name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.location.businessDisplayName").value("Chez Awa"))
            .andExpect(jsonPath("$.lines.length()").value(1))
            .andExpect(jsonPath("$.lines[0].productName").value("Riz gras"))
            .andExpect(jsonPath("$.lines[0].quantity").value(2))
            .andExpect(jsonPath("$.lines[0].unitPrice.amountMinorUnits").value(3000))
            .andExpect(jsonPath("$.lines[0].currentUnitPrice.amountMinorUnits").value(3000))
            .andExpect(jsonPath("$.lines[0].priceChanged").value(false))
            .andExpect(jsonPath("$.lines[0].lineTotal.amountMinorUnits").value(6000))
            .andExpect(jsonPath("$.lines[0].available").value(true))
            .andExpect(jsonPath("$.lines[0].options[0].name").value("Large"))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(6000))
            .andExpect(jsonPath("$.canOrder").value(true))
            .andExpect(jsonPath("$.customerId").doesNotExist());
    }

    @Test
    void getReturnsTheSameCartAndAMissingOptionIdsFieldMeansNoOptions() throws Exception {
        var plain = seed.product(business, category, "Attieke", 1500, "ACTIVE");
        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"locationId\":\"%s\",\"productId\":\"%s\",\"quantity\":1}".formatted(location, plain)))
            .andExpect(status().isCreated());

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.lines[0].productName").value("Attieke"))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(1500));
    }

    @Test
    void theSameItemMergesAndPutSetsTheQuantity() throws Exception {
        addRizWith(customerToken, regular, 1);
        var second = addRizWith(customerToken, regular, 2);
        var line = firstLineId(second);

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(1))
            .andExpect(jsonPath("$.lines[0].quantity").value(3));

        mockMvc.perform(put(BASE + "/items/" + line).header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content("{\"quantity\":5}"))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.lines[0].quantity").value(5))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(12500));
    }

    @Test
    void deletingTheLastLineEmptiesTheCartAndDeletingTheCartClearsIt() throws Exception {
        var added = addRizWith(customerToken, regular, 1);
        var line = firstLineId(added);

        mockMvc.perform(delete(BASE + "/items/" + line).header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.lines.length()").value(0));

        addRizWith(customerToken, regular, 1);
        mockMvc.perform(delete(BASE).header("Authorization", customerToken)).andExpect(status().isNoContent());
        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(0));
        mockMvc.perform(delete(BASE).header("Authorization", customerToken)).andExpect(status().isNoContent());
    }

    @Test
    void aPriceChangeIsShownWithBothPrices() throws Exception {
        addRizWith(customerToken, regular, 1);
        seed.setProductPrice(riz, 3000);

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines[0].unitPrice.amountMinorUnits").value(2500))
            .andExpect(jsonPath("$.lines[0].currentUnitPrice.amountMinorUnits").value(3000))
            .andExpect(jsonPath("$.lines[0].priceChanged").value(true))
            .andExpect(jsonPath("$.subtotal.amountMinorUnits").value(3000));
    }

    @Test
    void addingFromAnotherLocationIsAConflict() throws Exception {
        addRizWith(customerToken, regular, 1);
        var otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        var otherLocation = seed.location(otherBusiness, "Bakary ACI", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(otherLocation, otherBusiness, "08:00", "22:00");
        var otherProduct = seed.product(otherBusiness, category, "Poulet", 3000, "ACTIVE");

        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(otherLocation, otherProduct, "[]", 1)))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.code").value("CONFLICT"));
    }

    @Test
    void aClosedRestaurantIsAnUnprocessableEntity() throws Exception {
        seed.setLocationStatus(location, "CLOSED");

        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(location, riz, ids(regular), 1)))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("DOMAIN_RULE_VIOLATED"))
            .andExpect(jsonPath("$.detail").value(containsString("LOCATION_CLOSED")));
    }

    @Test
    void unknownLocationsAndProductsAreNotFound() throws Exception {
        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(UUID.randomUUID(), riz, ids(regular), 1)))
            .andExpect(status().isNotFound());
        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(addBody(location, UUID.randomUUID(), "[]", 1)))
            .andExpect(status().isNotFound());
    }

    @Test
    void invalidBodiesAreBadRequests() throws Exception {
        var bad = new String[] {
            addBody(location, riz, ids(regular), 0),
            addBody(location, riz, ids(regular), 21),
            addBody(location, riz, "[]", 1),
            addBody(location, riz, ids(regular, large), 1),
            addBody(location, riz, ids(regular, regular), 1),
            addBody(location, riz, ids(UUID.randomUUID()), 1),
            "{\"productId\":\"%s\",\"quantity\":1}".formatted(riz),
            "{\"locationId\":\"%s\",\"quantity\":1}".formatted(location),
            "{\"locationId\":\"%s\",\"productId\":\"%s\"}".formatted(location, riz),
            "{\"locationId\":\"not-a-uuid\",\"productId\":\"%s\",\"quantity\":1}".formatted(riz),
            "{not json"
        };

        for (var json : bad) {
            mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isBadRequest());
        }
        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken).contentType(MediaType.APPLICATION_JSON))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get(BASE).header("Authorization", customerToken)).andExpect(jsonPath("$.lines.length()").value(0));
    }

    @Test
    void invalidQuantityUpdatesAreBadRequests() throws Exception {
        var line = firstLineId(addRizWith(customerToken, regular, 1));

        for (var body : new String[] {"{\"quantity\":0}", "{\"quantity\":21}", "{}", "{not json"}) {
            mockMvc.perform(put(BASE + "/items/" + line).header("Authorization", customerToken)
                    .contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest());
        }
    }

    @Test
    void aForeignLineAndAMissingLineGetTheSameNotFound() throws Exception {
        var mine = firstLineId(addRizWith(customerToken, regular, 1));
        var missing = UUID.randomUUID().toString();

        for (var id : new String[] {mine, missing}) {
            mockMvc.perform(put(BASE + "/items/" + id).header("Authorization", otherCustomerToken)
                    .contentType(MediaType.APPLICATION_JSON).content("{\"quantity\":2}"))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
            mockMvc.perform(delete(BASE + "/items/" + id).header("Authorization", otherCustomerToken))
                .andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RESOURCE_NOT_FOUND"));
        }

        mockMvc.perform(get(BASE).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.lines.length()").value(0));
        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines[0].quantity").value(1));
    }

    @Test
    void aCustomerIdInTheBodyIsIgnored() throws Exception {
        var victim = UUID.randomUUID();
        var json = """
            {"locationId":"%s","productId":"%s","optionIds":%s,"quantity":1,"customerId":"%s"}
            """.formatted(location, riz, ids(regular), victim);

        mockMvc.perform(post(BASE + "/items").header("Authorization", customerToken)
                .contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isCreated());

        mockMvc.perform(get(BASE).header("Authorization", customerToken))
            .andExpect(jsonPath("$.lines.length()").value(1));
        mockMvc.perform(get(BASE).header("Authorization", otherCustomerToken))
            .andExpect(jsonPath("$.lines.length()").value(0));
    }
}
