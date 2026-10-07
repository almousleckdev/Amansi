package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Profile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.net.URI;
import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ActorTypeAuthenticationFilterIntegrationTests extends PostgresRedisIntegrationTest {

    @org.springframework.boot.test.context.TestConfiguration
    static class ProbeEndpoint {

        @RestController
        @Profile("actor-type-filter-probe-manual-registration-only")
        static class ProbeController {

            @GetMapping("/api/v1/customer/probe")
            public String customerProbe() {
                return AuthenticatedActorContext.current()
                    .map(token -> token.accountId().toString())
                    .orElse("none");
            }
        }

        @Bean
        ProbeController probeController() {
            return new ProbeController();
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    TokenService tokenService;

    @Test
    void requestWithNoTokenIsRejected() throws Exception {
        mockMvc.perform(get("/api/v1/customer/probe"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void requestWithACustomerAccessTokenIsAccepted() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isOk());
    }

    @Test
    void requestWithADriverTokenAgainstACustomerPathIsRejected() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void requestWithAPhoneVerificationPurposeTokenAgainstAnAccessOnlyPathIsRejected() throws Exception {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION, Duration.ofMinutes(10));

        mockMvc.perform(get("/api/v1/customer/probe").header("Authorization", "Bearer " + token))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void publicOtpRequestPathIsNeverBlockedByTheFilter() throws Exception {
        mockMvc.perform(get("/api/v1/customer/auth/otp/request-probe"))
            .andExpect(status().isNotFound());
    }

    @Test
    void percentEncodedDriverStatusPathIsRejectedWithoutAValidToken() throws Exception {
        mockMvc.perform(get(URI.create("/api/v1/dri%76er/auth/status")))
            .andExpect(status().isUnauthorized());
    }
}
