package com.amansi.footprint.interfaces;

import com.amansi.footprint.domain.FootprintPolicy;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class FootprintControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String FOOTPRINTS = "/api/v1/customer/footprints";

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired JdbcTemplate jdbc;

    StorefrontSeed seed;
    String customer;
    String otherCustomer;
    UUID chezAwa;
    UUID leJardin;

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @BeforeEach
    void seedData() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        jdbc.update("delete from footprint.visit");
        customer = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        otherCustomer = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        chezAwa = seed.business("Chez Awa", "ACTIVE");
        var awaLocation = seed.location(chezAwa, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(awaLocation, chezAwa, "00:00", "23:59");
        leJardin = seed.business("Le Jardin", "ACTIVE");
        var jardinLocation = seed.location(leJardin, "Jardin ACI", 12.6500, -8.0100, "OPEN", 5000);
        seed.hoursEveryDay(jardinLocation, leJardin, "00:00", "23:59");
    }

    private void view(String token, UUID business) throws Exception {
        mockMvc.perform(put(FOOTPRINTS + "/" + business).header("Authorization", token)).andExpect(status().isNoContent());
    }

    @Test
    void everyFootprintRouteNeedsALoggedInCustomer() throws Exception {
        mockMvc.perform(get(FOOTPRINTS)).andExpect(status().isUnauthorized());
        mockMvc.perform(put(FOOTPRINTS + "/" + chezAwa)).andExpect(status().isUnauthorized());
        mockMvc.perform(delete(FOOTPRINTS)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(FOOTPRINTS).header("Authorization", bearer(UUID.randomUUID(), ActorType.DRIVER)))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void viewedRestaurantsAreListedNewestFirstAndOnlyOncePerRestaurant() throws Exception {
        view(customer, chezAwa);
        view(customer, leJardin);
        view(customer, chezAwa);

        mockMvc.perform(get(FOOTPRINTS).header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items.length()").value(2))
            .andExpect(jsonPath("$.items[0].businessId").value(chezAwa.toString()))
            .andExpect(jsonPath("$.items[0].displayName").value("Chez Awa"))
            .andExpect(jsonPath("$.items[0].available").value(true))
            .andExpect(jsonPath("$.items[1].businessId").value(leJardin.toString()));
    }

    @Test
    void anUnknownRestaurantAnswersNotFound() throws Exception {
        mockMvc.perform(put(FOOTPRINTS + "/" + UUID.randomUUID()).header("Authorization", customer))
            .andExpect(status().isNotFound());
    }

    @Test
    void customersNeverSeeEachOthersFootprints() throws Exception {
        view(customer, chezAwa);

        mockMvc.perform(get(FOOTPRINTS).header("Authorization", otherCustomer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void oneFootprintCanBeRemovedAndAllCanBeCleared() throws Exception {
        view(customer, chezAwa);
        view(customer, leJardin);

        mockMvc.perform(delete(FOOTPRINTS + "/" + chezAwa).header("Authorization", customer)).andExpect(status().isNoContent());
        mockMvc.perform(get(FOOTPRINTS).header("Authorization", customer))
            .andExpect(jsonPath("$.items.length()").value(1));

        mockMvc.perform(delete(FOOTPRINTS).header("Authorization", customer)).andExpect(status().isNoContent());
        mockMvc.perform(get(FOOTPRINTS).header("Authorization", customer))
            .andExpect(jsonPath("$.items.length()").value(0));
    }

    @Test
    void onlyTheNewestVisitsAreKept() throws Exception {
        var customerId = UUID.randomUUID();
        var token = bearer(customerId, ActorType.CUSTOMER);
        for (var i = 0; i < FootprintPolicy.MAX_VISITS; i++) {
            jdbc.update(
                "insert into footprint.visit (customer_id, business_id, last_viewed_at) values (?, ?, now() - make_interval(mins => ?))",
                customerId, UUID.randomUUID(), i + 10);
        }

        view(token, chezAwa);

        var total = jdbc.queryForObject("select count(*) from footprint.visit where customer_id = ?", Integer.class, customerId);
        assertThat(total).isEqualTo(FootprintPolicy.MAX_VISITS);
        mockMvc.perform(get(FOOTPRINTS).header("Authorization", token))
            .andExpect(jsonPath("$.items[0].businessId").value(chezAwa.toString()));
    }
}
