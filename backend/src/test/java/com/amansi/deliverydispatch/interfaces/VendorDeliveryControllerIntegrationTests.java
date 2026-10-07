package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import tools.jackson.databind.ObjectMapper;

import java.time.Clock;
import java.time.Duration;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class VendorDeliveryControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String PATH = "/api/v1/vendor/deliveries";
    private static final Set<String> KEYS = Set.of(
        "deliveryId", "orderId", "orderReference", "status", "driverFirstName", "dropoffLandmark",
        "dropoffNeighborhood", "itemCount", "distanceMeters", "createdAt", "assignedAt", "pickedUpAt", "deliveredAt");

    @Autowired MockMvc mockMvc;
    @Autowired ObjectMapper objectMapper;
    @Autowired TokenService tokenService;
    @Autowired DriverAccountRepository accounts;
    @Autowired DispatchService dispatch;
    @Autowired Clock clock;

    StorefrontSeed seed;
    DispatchScenario scenario;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
    }

    private String bearer(UUID accountId, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(accountId, type, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void theRouteNeedsAVendorToken() throws Exception {
        mockMvc.perform(get(PATH)).andExpect(status().isUnauthorized());
        mockMvc.perform(get(PATH).header("Authorization", bearer(UUID.randomUUID(), ActorType.CUSTOMER)))
            .andExpect(status().isUnauthorized());
        mockMvc.perform(get(PATH).header("Authorization", bearer(UUID.randomUUID(), ActorType.DRIVER)))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aVendorSeesOnlyItsOwnDeliveriesWithoutCustomerOrCodeDetails() throws Exception {
        var own = scenario.readyOrder(UUID.randomUUID(), clock.instant());
        var other = scenario.readyOrder(UUID.randomUUID(), clock.instant());
        dispatch.createTaskFor(own);
        dispatch.createTaskFor(other);
        var token = bearer(seed.staffAccount(own.businessId()), ActorType.VENDOR_STAFF);

        var response = mockMvc.perform(get(PATH).header("Authorization", token))
            .andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
        var page = objectMapper.readTree(response);

        assertThat(page.get("total").asInt()).isEqualTo(1);
        var item = page.get("items").get(0);
        assertThat(new TreeSet<>(item.propertyNames())).containsExactlyInAnyOrderElementsOf(KEYS);
        assertThat(item.get("orderReference").asText()).isEqualTo(own.reference());
        assertThat(item.get("status").asText()).isEqualTo("UNASSIGNED");
        assertThat(item.get("driverFirstName").isNull()).isTrue();
        assertThat(response).doesNotContain(other.reference()).doesNotContain("deliveryCode")
            .doesNotContain("recipient").doesNotContain("Awa Traore").doesNotContain("+22370000000")
            .doesNotContain("latitude").doesNotContain("Fee").doesNotContain("customerId");
    }

    @Test
    void theNewestDeliveryComesFirstAndPagesAreBounded() throws Exception {
        var first = scenario.readyOrder(UUID.randomUUID(), clock.instant());
        dispatch.createTaskFor(first);
        var token = bearer(seed.staffAccount(first.businessId()), ActorType.VENDOR_STAFF);

        mockMvc.perform(get(PATH).param("size", "500").header("Authorization", token))
            .andExpect(status().isOk());
        mockMvc.perform(get(PATH).param("page", "5").header("Authorization", token)).andExpect(status().isOk());
    }
}
