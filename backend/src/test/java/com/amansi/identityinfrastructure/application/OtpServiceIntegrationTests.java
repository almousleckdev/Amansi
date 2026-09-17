package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.platform.api.ExpiredResourceException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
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
class OtpServiceIntegrationTests {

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
    static void datasourceProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

    @Autowired
    OtpService otpService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Test
    void requestingThenVerifyingWithTheCorrectCodeSucceeds() {
        var phone = PhoneNumber.of("+22370000001");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        String key = "otp:CUSTOMER_PHONE_AUTH:+22370000001";
        String code = redisTemplate.<String, String>opsForHash().get(key, "code");

        otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, code);
    }

    @Test
    void verifyingWithTheWrongCodeThrowsInvalidCredentials() {
        var phone = PhoneNumber.of("+22370000002");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void verifyingWithNoPriorRequestThrowsExpiredResource() {
        var phone = PhoneNumber.of("+22370000003");

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "123456"))
            .isInstanceOf(ExpiredResourceException.class);
    }

    @Test
    void aFourthRequestWithinTenMinutesIsRateLimited() {
        var phone = PhoneNumber.of("+22370000004");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH))
            .isInstanceOf(RateLimitedException.class);
    }

    @Test
    void fiveWrongAttemptsInvalidatesTheCodeEarly() {
        var phone = PhoneNumber.of("+22370000005");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        for (int i = 0; i < 5; i++) {
            assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"));
        }

        assertThatThrownBy(() -> otpService.verifyOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH, "000000"))
            .isInstanceOf(ExpiredResourceException.class);
    }

    @Test
    void aDifferentPurposeForTheSamePhoneSharesTheSameRateLimit() {
        var phone = PhoneNumber.of("+22370000006");
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(phone, OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.requestOtp(phone, OtpPurpose.CUSTOMER_LINK_PHONE))
            .isInstanceOf(RateLimitedException.class);
    }
}
