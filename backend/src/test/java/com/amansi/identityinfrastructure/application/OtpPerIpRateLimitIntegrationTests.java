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
class OtpPerIpRateLimitIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void lowPerIpLimit(DynamicPropertyRegistry registry) {
        registry.add("amansi.otp.per-ip-limit", () -> 2);
        registry.add("amansi.otp.global-limit", () -> 1000);
        registry.add("amansi.otp.daily-send-ceiling", () -> 1000);
    }

    @Autowired
    OtpService otpService;

    @Test
    void aThirdRequestFromTheSameIpWithinTheWindowIsRateLimitedEvenForDifferentPhoneNumbers() {
        otpService.requestOtp(PhoneNumber.of("+22371000001"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.1");
        otpService.requestOtp(PhoneNumber.of("+22371000002"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.1");

        assertThatThrownBy(() -> otpService.requestOtp(PhoneNumber.of("+22371000003"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.1"))
            .isInstanceOf(RateLimitedException.class);
    }

    @Test
    void requestsFromADifferentIpDoNotShareTheLimit() {
        otpService.requestOtp(PhoneNumber.of("+22371000004"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.2");
        otpService.requestOtp(PhoneNumber.of("+22371000005"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.2");

        otpService.requestOtp(PhoneNumber.of("+22371000006"), OtpPurpose.CUSTOMER_PHONE_AUTH, "41.1.1.3");
    }

    @Test
    void requestsWithNoIpAddressAreNotPerIpLimited() {
        otpService.requestOtp(PhoneNumber.of("+22371000007"), OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(PhoneNumber.of("+22371000008"), OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(PhoneNumber.of("+22371000009"), OtpPurpose.CUSTOMER_PHONE_AUTH);
    }
}
