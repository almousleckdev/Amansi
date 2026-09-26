package com.amansi.storefront.interfaces;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.ObjectMapper;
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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class StorefrontControllerIntegrationTests {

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

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    String customerToken;
    UUID business;
    UUID location;

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        customerToken = "Bearer " + tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        var category = seed.category("Mains", "ACTIVE");
        var group = seed.menuGroup(business, "Mains", 1);
        var product = seed.product(business, category, "Riz gras", 2500, "ACTIVE");
        seed.menuGroupProduct(business, group, product);
        seed.optionGroup(business, product, "Size", true, 1, 1, 1);
    }

    @Test
    void listRequiresAToken() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void listRefusesANonCustomerToken() throws Exception {
        var vendorToken = tokenService.issueAccessToken(
            UUID.randomUUID(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", "Bearer " + vendorToken))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void listReturnsLocationsWithAvailabilityAndOrderingFlags() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations")
                .param("lat", "12.6392").param("lng", "-8.0029")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.total").value(1))
            .andExpect(jsonPath("$.items[0].name").value("Awa Hamdallaye"))
            .andExpect(jsonPath("$.items[0].business.displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].availability").value("OPEN"))
            .andExpect(jsonPath("$.items[0].deliverable").value(true))
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listWithoutAPinStillWorks() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items[0].distanceMeters").doesNotExist())
            .andExpect(jsonPath("$.items[0].canOrder").value(true));
    }

    @Test
    void listClampsAnOversizedPageSize() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "1000")
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.size").value(50));
    }

    @Test
    void listRejectsBadPagingValues() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("page", "-1")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("size", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsAPinWithOnlyOneCoordinate() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lat", "12.6")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/customer/storefront/locations").param("lng", "-8.0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void listRejectsOutOfRangeAndNonFiniteCoordinates() throws Exception {
        for (var bad : new String[][] {{"91", "0"}, {"0", "181"}, {"NaN", "0"}, {"0", "Infinity"}}) {
            mockMvc.perform(get("/api/v1/customer/storefront/locations")
                    .param("lat", bad[0]).param("lng", bad[1])
                    .header("Authorization", customerToken))
                .andExpect(status().isBadRequest());
        }
    }

    @Test
    void menuReturnsTheLocationAndItsGroupedProducts() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .header("Authorization", customerToken))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.location.canOrder").value(true))
            .andExpect(jsonPath("$.menuGroups[0].name").value("Mains"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].name").value("Riz gras"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.amountMinorUnits").value(2500))
            .andExpect(jsonPath("$.menuGroups[0].products[0].price.currency").value("XOF"))
            .andExpect(jsonPath("$.menuGroups[0].products[0].optionGroups[0].name").value("Size"));
    }

    @Test
    void menuOfAnUnknownLocationIsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", UUID.randomUUID())
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound());
    }

    @Test
    void menuOfASuspendedBusinessLooksIdenticalToAnUnknownLocation() throws Exception {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var hidden = seed.location(suspended, "Hidden", 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(hidden, suspended, "08:00", "22:00");

        var unknown = UUID.randomUUID();
        var suspendedResponse = mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", hidden)
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andReturn().getResponse().getContentAsString();
        var unknownResponse = mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", unknown)
                .header("Authorization", customerToken))
            .andExpect(status().isNotFound())
            .andReturn().getResponse().getContentAsString();

        assertThat(withoutVolatileFields(suspendedResponse, hidden))
            .isEqualTo(withoutVolatileFields(unknownResponse, unknown));
    }

    private static Map<String, Object> withoutVolatileFields(String body, UUID locationId) throws Exception {
        var fields = new TreeMap<>(new ObjectMapper().readValue(body, new TypeReference<Map<String, Object>>() { }));
        fields.remove("traceId");
        fields.remove("timestamp");
        fields.replaceAll((key, value) -> value.toString().replace(locationId.toString(), "ID"));
        return fields;
    }

    @Test
    void menuRejectsAPinWithOnlyOneCoordinate() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location).param("lat", "12.6")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void menuRejectsAnOutOfRangePin() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .param("lat", "91").param("lng", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void menuRejectsANonNumericLatitude() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location)
                .param("lat", "abc").param("lng", "0")
                .header("Authorization", customerToken))
            .andExpect(status().isBadRequest());
    }

    @Test
    void menuRequiresACustomerToken() throws Exception {
        mockMvc.perform(get("/api/v1/customer/storefront/locations/{id}/menu", location))
            .andExpect(status().isUnauthorized());
    }
}
