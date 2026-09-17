package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import tools.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@Testcontainers
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class DriverAuthControllerIntegrationTests {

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
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper objectMapper;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Autowired
    DriverAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    private String currentOtpCode(String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:DRIVER_PHONE_AUTH:%s".formatted(phone), "code");
    }

    @Test
    void newDriverOtpVerificationReturnsAPendingStatusNotAFullToken() throws Exception {
        String phone = "+22375000001";

        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode(phone);

        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.approved").value(false))
            .andExpect(jsonPath("$.status").value("PENDING_APPROVAL"))
            .andExpect(jsonPath("$.statusToken").isNotEmpty())
            .andExpect(jsonPath("$.accessToken").doesNotExist());
    }

    @Test
    void requestingOtpWithANullPhoneNumberReturnsBadRequestNotAServerError() throws Exception {
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"phoneNumber\": null}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void requestingOtpWithAMissingPhoneNumberReturnsBadRequestNotAServerError() throws Exception {
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void statusEndpointWithAValidStatusTokenReturnsTheCurrentStatus() throws Exception {
        String phone = "+22375000002";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode(phone);

        var verifyResponse = mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        var authResponse = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), DriverAuthenticationResponse.class);

        mockMvc.perform(get("/api/v1/driver/auth/status")
                .header("Authorization", "Bearer " + authResponse.statusToken()))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("PENDING_APPROVAL"));
    }

    @Test
    void anApprovedDriverReceivesAFullAccessTokenOnNextAuthentication() throws Exception {
        String phone = "+22375000003";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))));

        var account = accountRepository.findByPhoneNumber(com.amansi.sharedkernel.PhoneNumber.of(phone)).orElseThrow();
        account.approve();
        accountRepository.save(account);

        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));

        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.approved").value(true))
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void aCustomerTokenCannotReachTheDriverStatusEndpoint() throws Exception {
        String customerToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(get("/api/v1/driver/auth/status")
                .header("Authorization", "Bearer " + customerToken))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void refreshEndpointIssuesANewDriverTokenPair() throws Exception {
        String phone = "+22375000004";
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))));

        var account = accountRepository.findByPhoneNumber(com.amansi.sharedkernel.PhoneNumber.of(phone)).orElseThrow();
        account.approve();
        accountRepository.save(account);
        mockMvc.perform(post("/api/v1/driver/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));

        var verifyResponse = mockMvc.perform(post("/api/v1/driver/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, currentOtpCode(phone)))))
            .andReturn();
        var authResponse = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), DriverAuthenticationResponse.class);

        mockMvc.perform(post("/api/v1/driver/auth/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new RefreshRequest(authResponse.refreshToken()))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }
}
