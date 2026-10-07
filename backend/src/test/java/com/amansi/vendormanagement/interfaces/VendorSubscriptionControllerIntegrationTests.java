package com.amansi.vendormanagement.interfaces;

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
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class VendorSubscriptionControllerIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String SUBSCRIPTION = "/api/v1/vendor/subscription";

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    StorefrontSeed seed;
    UUID business;
    UUID otherBusiness;

    @BeforeEach
    void seedRestaurants() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Awa", "ACTIVE");
        otherBusiness = seed.business("Chez Bakary", "ACTIVE");
        seed.subscription(business, Instant.now().plus(Duration.ofDays(10)));
        seed.subscription(otherBusiness, Instant.now().minus(Duration.ofDays(1)));
    }

    private String tokenOf(UUID businessId, String role) {
        return "Bearer " + tokenService.issueAccessToken(
            seed.staffAccount(businessId, role), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }

    @Test
    void anOwnerSeesTheirOwnSubscriptionAndNeverAnotherRestaurants() throws Exception {
        mockMvc.perform(get(SUBSCRIPTION).header("Authorization", tokenOf(business, "OWNER")))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subscription.businessId").value(business.toString()))
            .andExpect(jsonPath("$.subscription.monthlyFee").value(10000))
            .andExpect(jsonPath("$.subscription.currency").value("XOF"))
            .andExpect(jsonPath("$.subscription.status").value("CURRENT"))
            .andExpect(jsonPath("$.payments", hasSize(0)));
        mockMvc.perform(get(SUBSCRIPTION).header("Authorization", tokenOf(otherBusiness, "OWNER")))
            .andExpect(jsonPath("$.subscription.businessId").value(otherBusiness.toString()))
            .andExpect(jsonPath("$.subscription.status").value("GRACE"));
    }

    @Test
    void staffWithoutFinanceAccessCannotSeeTheSubscription() throws Exception {
        mockMvc.perform(get(SUBSCRIPTION).header("Authorization", tokenOf(business, "STAFF")))
            .andExpect(status().isForbidden());
    }

    @Test
    void aSuspendedRestaurantCanStillSeeWhatItOwesButNothingElse() throws Exception {
        var suspended = seed.business("Chez Suspendu", "SUSPENDED");
        seed.subscription(suspended, Instant.now().minus(Duration.ofDays(10)));
        var token = tokenOf(suspended, "OWNER");

        mockMvc.perform(get(SUBSCRIPTION).header("Authorization", token))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.subscription.status").value("LAPSED"));
        mockMvc.perform(get("/api/v1/vendor/orders").header("Authorization", token))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("BUSINESS_SUSPENDED"));
    }

    @Test
    void anAnonymousCallerIsRefused() throws Exception {
        mockMvc.perform(get(SUBSCRIPTION)).andExpect(status().isUnauthorized());
    }
}
