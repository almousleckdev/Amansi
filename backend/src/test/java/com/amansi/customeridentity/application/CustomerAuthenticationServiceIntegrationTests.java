package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CustomerAuthenticationServiceIntegrationTests {

    @Autowired
    CustomerAuthenticationService service;

    @Autowired
    CustomerAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    private String currentOtpCode(String purpose, String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:%s:%s".formatted(purpose, phone), "code");
    }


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

    @Test
    void phoneOtpFlowCreatesANewVerifiedAccountAndIssuesATokenPair() {
        var phone = PhoneNumber.of("+22371000001");
        service.requestPhoneOtp(phone);
        String code = currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000001");

        var tokenPair = service.verifyPhoneOtpAndAuthenticate(phone, code);

        var authenticated = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId());
        assertThat(account).isPresent();
        assertThat(account.get().phoneVerified()).isTrue();
    }

    @Test
    void phoneOtpFlowFindsTheExistingAccountOnASecondAuthentication() {
        var phone = PhoneNumber.of("+22371000002");
        service.requestPhoneOtp(phone);
        var firstPair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000002"));
        var firstAccountId = tokenService.validateAccessToken(firstPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        service.requestPhoneOtp(phone);
        var secondPair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000002"));
        var secondAccountId = tokenService.validateAccessToken(secondPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        assertThat(secondAccountId).isEqualTo(firstAccountId);
    }

    @Test
    void googleAuthenticationForANewAccountRequiresPhoneVerification() {
        var result = service.authenticateWithGoogle(fakeVerifiedGoogleIdToken("google-sub-flow-1"));

        assertThat(result).isInstanceOf(PhoneVerificationRequiredResult.class);
    }

    @Test
    void completingPhoneLinkAfterGoogleIssuesAFullyAuthenticatedTokenPair() {
        var result = (PhoneVerificationRequiredResult) service.authenticateWithGoogle(fakeVerifiedGoogleIdToken("google-sub-flow-2"));
        var verified = tokenService.validateAccessToken(result.verificationToken(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);

        var phone = PhoneNumber.of("+22371000003");
        service.requestLinkPhoneOtp(verified.accountId(), phone);
        String code = currentOtpCode("CUSTOMER_LINK_PHONE", "+22371000003");

        var tokenPair = service.completePhoneLinkAndAuthenticate(verified.accountId(), phone, code);

        var authenticated = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId());
        assertThat(account).isPresent();
        assertThat(account.get().phoneVerified()).isTrue();
        assertThat(account.get().phoneNumber()).isEqualTo(phone);
    }

    @Test
    void linkingAPhoneAlreadyOwnedByAnotherAccountThrowsDataIntegrityViolation() {
        var phone = PhoneNumber.of("+22371000005");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000005"));

        var result = (PhoneVerificationRequiredResult) service.authenticateWithGoogle(fakeVerifiedGoogleIdToken("google-sub-conflict"));
        var verified = tokenService.validateAccessToken(result.verificationToken(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION);

        service.requestLinkPhoneOtp(verified.accountId(), phone);
        String code = currentOtpCode("CUSTOMER_LINK_PHONE", "+22371000005");

        assertThatThrownBy(() -> service.completePhoneLinkAndAuthenticate(verified.accountId(), phone, code))
            .isInstanceOf(DataIntegrityViolationException.class);
    }

    @Test
    void refreshingATokenPairIssuesANewOne() {
        var phone = PhoneNumber.of("+22371000004");
        service.requestPhoneOtp(phone);
        var original = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000004"));

        var refreshed = service.refresh(original.refreshToken());

        assertThat(refreshed.accessToken()).isNotEqualTo(original.accessToken());
    }

    @Test
    void settingAPasswordThenLoggingInWithItIssuesATokenPair() {
        var phone = PhoneNumber.of("+22371000006");
        service.requestPhoneOtp(phone);
        var pair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000006"));
        var accountId = tokenService.validateAccessToken(pair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        service.setPassword(accountId, "a-strong-password");
        var loginPair = service.authenticateWithPassword(phone, "a-strong-password");

        var authenticated = tokenService.validateAccessToken(loginPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(accountId);
    }

    @Test
    void loggingInWithTheWrongPasswordIsRejected() {
        var phone = PhoneNumber.of("+22371000007");
        service.requestPhoneOtp(phone);
        var pair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000007"));
        var accountId = tokenService.validateAccessToken(pair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();
        service.setPassword(accountId, "a-strong-password");

        assertThatThrownBy(() -> service.authenticateWithPassword(phone, "the-wrong-password"))
            .isInstanceOf(com.amansi.platform.api.InvalidCredentialsException.class);
    }

    @Test
    void settingATooShortPasswordIsRejected() {
        var phone = PhoneNumber.of("+22371000010");
        service.requestPhoneOtp(phone);
        var pair = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("CUSTOMER_PHONE_AUTH", "+22371000010"));
        var accountId = tokenService.validateAccessToken(pair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();

        assertThatThrownBy(() -> service.setPassword(accountId, "short"))
            .isInstanceOf(IllegalArgumentException.class);
    }

    private String fakeVerifiedGoogleIdToken(String subject) {
        return "test-only-not-a-real-jwt:" + subject;
    }

    @TestConfiguration
    static class FakeVerifierConfig {
        @Bean
        @Primary
        GoogleIdTokenVerifier googleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }
    }
}
