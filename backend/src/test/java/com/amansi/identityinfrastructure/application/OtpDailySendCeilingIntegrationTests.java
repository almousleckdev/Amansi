package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;

import java.time.Instant;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
class OtpDailySendCeilingIntegrationTests extends PostgresRedisIntegrationTest {

    @DynamicPropertySource
    static void lowDailyCeiling(DynamicPropertyRegistry registry) {
        registry.add("amansi.otp.per-ip-limit", () -> 1000);
        registry.add("amansi.otp.global-limit", () -> 1000);
        registry.add("amansi.otp.daily-send-ceiling", () -> 2);
    }

    @Autowired OtpService otpService;
    @Autowired AdminUserRepository admins;
    @Autowired AccountNotificationService notifications;

    UUID adminId;

    @BeforeEach
    void setUp() {
        var admin = AdminUser.create("otp-ceiling-watcher-" + UUID.randomUUID(), "hash", Instant.now());
        admins.save(admin);
        adminId = admin.id();
    }

    @Test
    void theRequestThatReachesTheDailyCeilingSucceedsTheNextIsRejectedAndAnAdminIsNotifiedOnce() {
        otpService.requestOtp(PhoneNumber.of("+22373000001"), OtpPurpose.CUSTOMER_PHONE_AUTH);
        otpService.requestOtp(PhoneNumber.of("+22373000002"), OtpPurpose.CUSTOMER_PHONE_AUTH);

        assertThatThrownBy(() -> otpService.requestOtp(PhoneNumber.of("+22373000003"), OtpPurpose.CUSTOMER_PHONE_AUTH))
            .isInstanceOf(RateLimitedException.class);

        awaitCondition(() -> ceilingNotifications() == 1);
        assertThat(ceilingNotifications()).isEqualTo(1);
    }

    private long ceilingNotifications() {
        return notifications.pageOf(adminId, new PageRequest(0, 50)).items().stream()
            .filter(item -> item.type() == NotificationType.OTP_DAILY_CEILING_REACHED)
            .count();
    }

    private void awaitCondition(BooleanSupplier condition) {
        for (var attempt = 0; attempt < 100 && !condition.getAsBoolean(); attempt++) {
            try {
                Thread.sleep(100);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }
}
