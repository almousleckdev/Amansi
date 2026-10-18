package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

import java.time.Duration;
import java.util.List;
import java.util.UUID;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static com.amansi.testsupport.MutableClockConfiguration.START;
import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Import(MutableClockConfiguration.class)
class DriverDaySummaryIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired MutableClock clock;
    @Autowired DispatchService dispatch;
    @Autowired DispatchJob job;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DriverDaySummaryService summary;
    @Autowired DriverLocationStore locations;
    @Autowired DriverAccountRepository accounts;
    @Autowired DeliveryTaskRepository tasks;

    DispatchScenario scenario;
    UUID driver;

    @BeforeEach
    void reset() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        clock.advance(Duration.between(clock.instant(), START));
        driver = scenario.approvedDriver();
    }

    private void deliverOne() {
        var event = scenario.readyOrder(UUID.randomUUID(), clock.instant());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driver, deliveries.currentOffer(driver).orElseThrow().offer().id());
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driver, task.id(), step);
        }
        deliveries.complete(driver, task.id(), task.deliveryCode());
    }

    @Test
    void aDriverWhoDidNothingTodayHasAnEmptySummary() {
        var view = summary.today(driver);

        assertThat(view.deliveries()).isZero();
        assertThat(view.earning().amountMinorUnits()).isZero();
        assertThat(view.onlineSeconds()).isZero();
    }

    @Test
    void onlineTimeCountsFromGoingOnlineUntilGoingOffline() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(30));
        assertThat(summary.today(driver).onlineSeconds()).isEqualTo(1800);

        presence.goOffline(driver);
        clock.advance(Duration.ofMinutes(20));

        assertThat(summary.today(driver).onlineSeconds()).isEqualTo(1800);
    }

    @Test
    void goingOnlineTwiceKeepsOneSessionAndAddsUpSeveralSessions() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(10));
        presence.goOffline(driver);
        clock.advance(Duration.ofMinutes(5));
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(15));

        assertThat(summary.today(driver).onlineSeconds()).isEqualTo(25 * 60);
    }

    @Test
    void aDriverWhoStopsSendingLocationStopsCountingAfterTheHeartbeatTimeout() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(10));
        presence.reportLocation(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(10));

        redisForgetsPosition();
        job.runOnce();

        var countedUntilTimeout = 20 * 60L - 90;
        assertThat(summary.today(driver).onlineSeconds()).isEqualTo(countedUntilTimeout);
        clock.advance(Duration.ofMinutes(30));
        assertThat(summary.today(driver).onlineSeconds()).isEqualTo(countedUntilTimeout);
    }

    @Test
    void sendingLocationAgainAfterALapseOpensANewSession() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        redisForgetsPosition();
        job.runOnce();
        clock.advance(Duration.ofMinutes(5));

        presence.reportLocation(driver, fixes.at(ONE_KM_AWAY));
        clock.advance(Duration.ofMinutes(5));

        assertThat(summary.today(driver).onlineSeconds()).isBetween(5 * 60L, 5 * 60L + 5);
    }

    @Test
    void deliveriesAndEarningsCountOnlyTodaysCompletedDeliveries() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        deliverOne();
        deliverOne();

        var view = summary.today(driver);

        assertThat(view.deliveries()).isEqualTo(2);
        assertThat(view.earning().amountMinorUnits()).isEqualTo(2 * 1850);
        assertThat(view.earning().currency().name()).isEqualTo("XOF");

        clock.advance(Duration.ofDays(1));
        var tomorrow = summary.today(driver);
        assertThat(tomorrow.deliveries()).isZero();
        assertThat(tomorrow.earning().amountMinorUnits()).isZero();
    }

    @Test
    void anotherDriversDeliveriesAreNotCounted() {
        presence.goOnline(driver, fixes.at(ONE_KM_AWAY));
        deliverOne();

        assertThat(summary.today(scenario.approvedDriver()).deliveries()).isZero();
    }

    private void redisForgetsPosition() {
        locations.forget(driver);
    }
}
