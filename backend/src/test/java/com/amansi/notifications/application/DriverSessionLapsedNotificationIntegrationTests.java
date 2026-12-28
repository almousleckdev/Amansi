package com.amansi.notifications.application;

import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.notifications.domain.Notification;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.Clock;
import java.util.List;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class DriverSessionLapsedNotificationIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired DriverPresenceService presence;
    @Autowired DriverLocationStore locations;
    @Autowired DriverAccountRepository accounts;
    @Autowired AccountNotificationService notifications;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);

    DispatchScenario scenario;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
    }

    private List<NotificationType> inboxOf(UUID driverId) {
        return notifications.pageOf(driverId, new PageRequest(0, 50)).items().stream().map(Notification::type).toList();
    }

    private long setOfflineCountOf(UUID driverId) {
        return inboxOf(driverId).stream().filter(type -> type == NotificationType.DRIVER_SET_OFFLINE).count();
    }

    private void await(BooleanSupplier condition) {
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

    private UUID lapsedDriver() {
        var driverId = scenario.approvedDriver();
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        locations.forget(driverId);
        return driverId;
    }

    @Test
    void aRiderWhoseSessionLapsesIsToldOnceThatTheyAreOffline() {
        var driverId = lapsedDriver();

        assertThat(presence.closeLapsedSessions()).isEqualTo(1);
        await(() -> setOfflineCountOf(driverId) == 1);

        assertThat(presence.closeLapsedSessions()).isZero();
        var sentinel = lapsedDriver();
        presence.closeLapsedSessions();
        await(() -> setOfflineCountOf(sentinel) == 1);
        assertThat(setOfflineCountOf(driverId)).isEqualTo(1);
    }

    @Test
    void aRiderWhoKeepsReportingIsNotToldAnything() {
        var reporting = scenario.approvedDriver();
        presence.goOnline(reporting, fixes.at(ONE_KM_AWAY));
        var sentinel = lapsedDriver();

        assertThat(presence.closeLapsedSessions()).isEqualTo(1);
        await(() -> setOfflineCountOf(sentinel) == 1);

        assertThat(inboxOf(reporting)).doesNotContain(NotificationType.DRIVER_SET_OFFLINE);
    }

    @Test
    void aRiderWhoWentOfflineThemselvesIsNotToldAnything() {
        var leaving = scenario.approvedDriver();
        presence.goOnline(leaving, fixes.at(ONE_KM_AWAY));
        presence.goOffline(leaving);
        var sentinel = lapsedDriver();

        presence.closeLapsedSessions();
        await(() -> setOfflineCountOf(sentinel) == 1);

        assertThat(inboxOf(leaving)).doesNotContain(NotificationType.DRIVER_SET_OFFLINE);
    }
}
