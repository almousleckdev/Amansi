package com.amansi.customeridentity.interfaces;

import com.amansi.identityinfrastructure.application.AppleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import tools.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import java.time.Duration;
import java.util.UUID;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
class CustomerAuthControllerIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("amansi.security.jwt-secret", () -> "a".repeat(32));
    }

    @TestConfiguration
    static class FakeVerifierConfig {

        @Bean
        @Primary
        GoogleIdTokenVerifier googleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }

        @Bean
        @Primary
        AppleIdTokenVerifier appleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }
    }

    @Autowired
    MockMvc mockMvc;

    @Autowired
    ObjectMapper objectMapper;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Autowired
    TokenService tokenService;

    private String currentOtpCode(String purpose, String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:%s:%s".formatted(purpose, phone), "code");
    }

    @Test
    void fullPhoneOtpFlowReturnsAWorkingTokenPair() throws Exception {
        String phone = "+22372000001";

        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);

        mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty())
            .andExpect(jsonPath("$.refreshToken").isNotEmpty());
    }

    @Test
    void requestingOtpWithAMalformedPhoneNumberIsRejected() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("not-a-phone-number"))))
            .andExpect(status().isBadRequest());
    }

    @Test
    void requestingOtpWithANullPhoneNumberReturnsBadRequestNotAServerError() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"phoneNumber\": null}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void requestingOtpWithAMissingPhoneNumberReturnsBadRequestNotAServerError() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
                .contentType(MediaType.APPLICATION_JSON)
                .content("{}"))
            .andExpect(status().isBadRequest());
    }

    @Test
    void googleFlowThenPhoneLinkFlowReturnsAWorkingTokenPair() throws Exception {
        String idToken = "test-only-not-a-real-jwt:google-sub-controller-1";

        var googleResponse = mockMvc.perform(post("/api/v1/customer/auth/google")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new IdTokenRequest(idToken))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.phoneVerificationRequired").value(true))
            .andReturn();

        var oauthResult = objectMapper.readValue(googleResponse.getResponse().getContentAsString(), OAuthAuthenticationResponse.class);
        String verificationToken = oauthResult.verificationToken();
        String phone = "+22372000002";

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + verificationToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))))
            .andExpect(status().isAccepted());

        String code = currentOtpCode("CUSTOMER_LINK_PHONE", phone);

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/verify")
                .header("Authorization", "Bearer " + verificationToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void verifyPhoneEndpointRejectsAFullAccessTokenInsteadOfAPhoneVerificationToken() throws Exception {
        String accessToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + accessToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("+22372000003"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void aDriverTokenCannotReachAnyCustomerEndpointRequiringAuthentication() throws Exception {
        String driverAccessToken = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.DRIVER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        mockMvc.perform(post("/api/v1/customer/auth/verify-phone/otp/request")
                .header("Authorization", "Bearer " + driverAccessToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PhoneOtpRequest("+22372000004"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void refreshEndpointIssuesANewTokenPair() throws Exception {
        String phone = "+22372000005";
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);

        var verifyResponse = mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        var tokenPair = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), TokenPairResponse.class);

        mockMvc.perform(post("/api/v1/customer/auth/refresh")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new RefreshRequest(tokenPair.refreshToken()))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void settingAPasswordThenLoggingInWithItThroughTheControllerWorksEndToEnd() throws Exception {
        String phone = "+22372000006";
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);
        var verifyResponse = mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        var tokenPair = objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), TokenPairResponse.class);

        mockMvc.perform(post("/api/v1/customer/auth/password/set")
                .header("Authorization", "Bearer " + tokenPair.accessToken())
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new SetPasswordRequest("a-strong-password"))))
            .andExpect(status().isNoContent());

        mockMvc.perform(post("/api/v1/customer/auth/password/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PasswordLoginRequest(phone, "a-strong-password"))))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.accessToken").isNotEmpty());
    }

    @Test
    void settingAPasswordRequiresAuthentication() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/password/set")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new SetPasswordRequest("a-strong-password"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void loggingInWithAnUnregisteredPhoneReturnsNotFound() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/password/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PasswordLoginRequest("+22372000007", "anything-at-all"))))
            .andExpect(status().isNotFound());
    }

    private String signInWithOtp(String phone) throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/otp/request")
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new PhoneOtpRequest(phone))));
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", phone);
        var verifyResponse = mockMvc.perform(post("/api/v1/customer/auth/otp/verify")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new OtpVerifyRequest(phone, code))))
            .andReturn();
        return objectMapper.readValue(verifyResponse.getResponse().getContentAsString(), TokenPairResponse.class).accessToken();
    }

    private void setPassword(String accessToken, String password) throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/password/set")
                .header("Authorization", "Bearer " + accessToken)
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new SetPasswordRequest(password))))
            .andExpect(status().isNoContent());
    }

    private ResultActions changePassword(
            String accessToken, String currentPassword, String newPassword) throws Exception {
        return mockMvc.perform(post("/api/v1/customer/auth/password/change")
            .header("Authorization", "Bearer " + accessToken)
            .contentType(MediaType.APPLICATION_JSON)
            .content(objectMapper.writeValueAsString(new ChangePasswordRequest(currentPassword, newPassword))));
    }

    @Test
    void changingThePasswordReplacesItSoOnlyTheNewOneLogsIn() throws Exception {
        String phone = "+22372000008";
        String accessToken = signInWithOtp(phone);
        setPassword(accessToken, "the-first-password");

        changePassword(accessToken, "the-first-password", "the-second-password").andExpect(status().isNoContent());

        mockMvc.perform(post("/api/v1/customer/auth/password/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PasswordLoginRequest(phone, "the-second-password"))))
            .andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/customer/auth/password/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PasswordLoginRequest(phone, "the-first-password"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void changingThePasswordWithAWrongCurrentPasswordIsRefusedAndKeepsTheOldOne() throws Exception {
        String phone = "+22372000009";
        String accessToken = signInWithOtp(phone);
        setPassword(accessToken, "the-first-password");

        changePassword(accessToken, "not-the-password", "the-second-password")
            .andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.code").value("INVALID_CREDENTIALS"));

        mockMvc.perform(post("/api/v1/customer/auth/password/login")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new PasswordLoginRequest(phone, "the-first-password"))))
            .andExpect(status().isOk());
    }

    @Test
    void changingThePasswordBeforeOneIsSetIsRefused() throws Exception {
        String accessToken = signInWithOtp("+22372000010");

        changePassword(accessToken, "anything-at-all", "the-second-password")
            .andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("PASSWORD_NOT_SET"));
    }

    @Test
    void changingThePasswordRequiresAuthentication() throws Exception {
        mockMvc.perform(post("/api/v1/customer/auth/password/change")
                .contentType(MediaType.APPLICATION_JSON)
                .content(objectMapper.writeValueAsString(new ChangePasswordRequest("a", "b"))))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void repeatedWrongCurrentPasswordsAreRateLimited() throws Exception {
        String accessToken = signInWithOtp("+22372000011");
        setPassword(accessToken, "the-first-password");

        for (int attempt = 0; attempt < 5; attempt++) {
            changePassword(accessToken, "wrong-" + attempt, "the-second-password").andExpect(status().isUnauthorized());
        }

        changePassword(accessToken, "the-first-password", "the-second-password").andExpect(status().isTooManyRequests());
    }
}
