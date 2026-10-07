package com.amansi.cartordering.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Duration;
import java.util.UUID;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerPricingControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Test
    void aCustomerCanReadTheRulesThatPriceTheirOrder() throws Exception {
        var customer = "Bearer " + tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/pricing").header("Authorization", customer))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.minimumOrder").value(5000))
            .andExpect(jsonPath("$.commissionBasisPoints").value(1500))
            .andExpect(jsonPath("$.tiers", hasSize(2)))
            .andExpect(jsonPath("$.maxDeliveryMetersExclusive").value(16000));
    }

    @Test
    void anonymousVisitorsCannotReadThem() throws Exception {
        mockMvc.perform(get("/api/v1/customer/pricing")).andExpect(status().isUnauthorized());
    }
}
