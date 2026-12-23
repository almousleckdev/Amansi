package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
class OtpGlobalRateLimitIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void lowGlobalLimit(DynamicPropertyRegistry registry) {
        registry.add("amansi.otp.per-ip-limit", () -> 1000);
        registry.add("amansi.otp.global-limit", () -> 2);
        registry.add("amansi.otp.daily-send-ceiling", () -> 1000);
    }

    @Autowired
    OtpService otpService;

    @Test
    void aThirdRequestAcrossAnyPhoneOrIpWithinTheWindowIsGloballyRateLimited() {
        otpService.requestOtp(PhoneNumber.of("+22372000001"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.2.1.1");
        otpService.requestOtp(PhoneNumber.of("+22372000002"), OtpPurpose.DRIVER_PHONE_AUTH, "41.2.1.2");

        assertThatThrownBy(() -> otpService.requestOtp(PhoneNumber.of("+22372000003"), OtpPurpose.VENDOR_STAFF_PHONE_AUTH, "41.2.1.3"))
            .isInstanceOf(RateLimitedException.class);
    }
}
