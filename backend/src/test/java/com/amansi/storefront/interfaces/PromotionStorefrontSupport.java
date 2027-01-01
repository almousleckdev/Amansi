package com.amansi.storefront.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import tools.jackson.databind.ObjectMapper;

import java.time.Duration;
import java.time.Instant;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
abstract class PromotionStorefrontSupport extends PostgresRedisIntegrationTest {

    static final String STOREFRONT = "/api/v1/customer/storefront";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper json;

    @Autowired
    TokenService tokenService;

    @Autowired
    @Qualifier("adminJdbcTemplate")
    JdbcTemplate jdbc;

    StorefrontSeed seed;
    UUID category;
    UUID awa;
    UUID awaLocation;
    UUID fish;
    UUID rice;
    UUID soup;
    UUID customerId;
    String customer;
    Map<UUID, String> owners;

    @BeforeEach
    void seedRestaurant() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        owners = new HashMap<>();
        category = seed.category("Mains", "ACTIVE");
        awa = seed.business("Chez Awa", "ACTIVE");
        awaLocation = alwaysOpen(awa, "Awa Hamdallaye", 12.6392);
        fish = seed.product(awa, category, "Capitaine braisé", 6500, "ACTIVE");
        rice = seed.product(awa, category, "Riz au gras", 2500, "ACTIVE");
        soup = seed.product(awa, category, "Tô sauce gombo", 2000, "ACTIVE");
        customerId = UUID.randomUUID();
        customer = token(customerId, ActorType.CUSTOMER);
    }

    UUID alwaysOpen(UUID business, String name, double latitude) {
        var location = seed.location(business, name, latitude, -8.0029, "OPEN", 10000);
        seed.hoursEveryDay(location, business, "00:00", "23:59");
        return location;
    }

    String token(UUID account, ActorType actor) {
        return "Bearer " + tokenService.issueAccessToken(account, actor, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    String ownerOf(UUID business) {
        return owners.computeIfAbsent(business, id -> token(seed.staffAccount(id), ActorType.VENDOR_STAFF));
    }

    Map<String, Object> percentOff(long basisPoints, String selection, UUID... items) {
        var body = new LinkedHashMap<String, Object>();
        body.put("name", "Offre");
        body.put("target", "FOOD");
        body.put("kind", "PERCENTAGE");
        body.put("value", basisPoints);
        body.put("occasion", "OPENING");
        body.put("selection", selection);
        body.put("itemIds", List.of(items));
        body.put("validFrom", Instant.now().minus(Duration.ofDays(1)).toString());
        body.put("validUntil", Instant.now().plus(Duration.ofDays(30)).toString());
        return body;
    }

    String publish(UUID business, Map<String, Object> body) throws Exception {
        var owner = ownerOf(business);
        var created = mockMvc.perform(post("/api/v1/vendor/promotions").header("Authorization", owner)
                .contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)))
            .andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
        var id = json.readTree(created).get("id").asText();
        mockMvc.perform(post("/api/v1/vendor/promotions/" + id + "/submit").header("Authorization", owner)).andExpect(status().isOk());
        return id;
    }

    ResultActions nearby(String path) throws Exception {
        return mockMvc.perform(get(STOREFRONT + path).param("lat", "12.6392").param("lng", "-8.0029"));
    }

    ResultActions nearbyAs(String token, String path) throws Exception {
        return mockMvc.perform(get(STOREFRONT + path).param("lat", "12.6392").param("lng", "-8.0029").header("Authorization", token));
    }
}
