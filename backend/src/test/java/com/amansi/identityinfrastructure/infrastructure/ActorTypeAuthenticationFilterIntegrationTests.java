package com.amansi.identityinfrastructure.infrastructure;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.net.URI;
import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class ActorTypeAuthenticationFilterIntegrationTests {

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
