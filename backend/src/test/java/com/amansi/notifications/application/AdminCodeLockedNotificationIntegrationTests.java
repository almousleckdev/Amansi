package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.platformadmin.domain.AdminUser;
import com.amansi.platformadmin.domain.AdminUserRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class AdminCodeLockedNotificationIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired AdminUserRepository admins;
    @Autowired AccountNotificationService notifications;

    DispatchScenario scenario;
    UUID driverId;
    UUID adminId;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        driverId = scenario.approvedDriver();
        var admin = AdminUser.create("lock-watcher-" + UUID.randomUUID(), "hash", Instant.now());
        admins.save(admin);
        adminId = admin.id();
    }

    @Test
    void lockingTheDeliveryCodeNotifiesEveryActiveAdminOnceWithTheOrderVendorCustomerAndRider() {
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(UUID.randomUUID(), Instant.now());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driverId, task.id(), step);
        }
        var wrong = "0000".equals(task.deliveryCode()) ? "1111" : "0000";

        assertThat(deliveries.complete(driverId, task.id(), wrong)).isEqualTo(CompletionResult.WRONG_CODE);
        assertThat(deliveries.complete(driverId, task.id(), wrong)).isEqualTo(CompletionResult.WRONG_CODE);
        assertThat(lockNotifications()).isZero();
        assertThat(deliveries.complete(driverId, task.id(), wrong)).isEqualTo(CompletionResult.LOCKED);
        assertThat(deliveries.complete(driverId, task.id(), wrong)).isEqualTo(CompletionResult.LOCKED);

        awaitCondition(() -> lockNotifications() == 1);
        var params = notifications.pageOf(adminId, new PageRequest(0, 20)).items().stream()
            .filter(item -> item.type() == NotificationType.DELIVERY_CODE_LOCKED)
            .findFirst().orElseThrow().params();
        assertThat(params)
            .containsEntry("orderReference", task.orderReference())
            .containsEntry("deliveryId", task.id().toString())
            .containsEntry("vendorName", task.pickup().name())
            .containsEntry("customerId", task.customerId().toString())
            .containsEntry("driverId", driverId.toString())
            .containsEntry("failedAttempts", "3")
            .containsKeys("vendorAddress", "dropoffAddress", "lockedAt");
        assertThat(lockNotifications()).isEqualTo(1);
    }

    private long lockNotifications() {
        return notifications.pageOf(adminId, new PageRequest(0, 50)).items().stream()
            .filter(item -> item.type() == NotificationType.DELIVERY_CODE_LOCKED)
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
