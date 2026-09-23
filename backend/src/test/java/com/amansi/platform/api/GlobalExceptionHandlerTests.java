package com.amansi.platform.api;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class GlobalExceptionHandlerTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @DynamicPropertySource
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
    }

    @Autowired
    MockMvc mockMvc;

    @Test
    void domainExceptionMapsToUnprocessableEntityProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/domain-error"))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.title").value("Domain Rule Violated"))
            .andExpect(jsonPath("$.detail").value("simulated domain rule violation"));
    }

    @Test
    void resourceNotFoundExceptionMapsToNotFoundProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/not-found"))
            .andExpect(status().isNotFound())
            .andExpect(jsonPath("$.title").value("Resource Not Found"));
    }

    @Test
    void validationFailureMapsToBadRequestProblemDetailWithFieldErrors() throws Exception {
        mockMvc.perform(post("/diagnostics/validate")
                .contentType(org.springframework.http.MediaType.APPLICATION_JSON)
                .content("{}"))
            .andExpect(status().isBadRequest())
            .andExpect(jsonPath("$.title").value("Validation Failed"))
            .andExpect(jsonPath("$.errors").isArray())
            .andExpect(jsonPath("$.errors[0]").isNotEmpty());
    }

    @Test
    void rateLimitedExceptionMapsToTooManyRequestsProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/rate-limited"))
            .andExpect(status().isTooManyRequests())
            .andExpect(jsonPath("$.title").value("Rate Limited"));
    }

    @Test
    void expiredResourceExceptionMapsToGoneProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/expired-resource"))
            .andExpect(status().isGone())
            .andExpect(jsonPath("$.title").value("Resource Expired"));
    }

    @Test
    void invalidCredentialsExceptionMapsToUnauthorizedProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/invalid-credentials"))
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.title").value("Invalid Credentials"));
    }

    @Test
    void accountNotApprovedExceptionMapsToForbiddenProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/account-not-approved"))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.title").value("Account Not Approved"));
    }

    @Test
    void dataIntegrityViolationExceptionMapsToConflictProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/data-integrity-violation"))
            .andExpect(status().isConflict())
            .andExpect(jsonPath("$.title").value("Conflict"));
    }

    @Test
    void accountLockedExceptionMapsToForbiddenProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/account-locked"))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.title").value("Account Locked"));
    }

    @Test
    void authorizationDeniedExceptionMapsToForbiddenProblemDetail() throws Exception {
        mockMvc.perform(get("/diagnostics/authorization-denied"))
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.title").value("Authorization Denied"));
    }

    @Test
    void everyProblemDetailCarriesCodeTimestampInstanceAndTraceId() throws Exception {
        mockMvc.perform(get("/diagnostics/domain-error").header("X-Correlation-Id", "test-trace-id"))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.code").value("DOMAIN_RULE_VIOLATED"))
            .andExpect(jsonPath("$.timestamp").isNotEmpty())
            .andExpect(jsonPath("$.instance").value("/diagnostics/domain-error"))
            .andExpect(jsonPath("$.traceId").value("test-trace-id"));
    }
}
