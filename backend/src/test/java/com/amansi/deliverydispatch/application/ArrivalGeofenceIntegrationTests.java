package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.GeoPoint;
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
import java.util.UUID;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static com.amansi.testsupport.DispatchScenario.RESTAURANT;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest(properties = "amansi.dispatch.arrival-radius-meters=200")
@ActiveProfiles("test")
class ArrivalGeofenceIntegrationTests extends PostgresRedisIntegrationTest {

    private static final GeoPoint CUSTOMER_HOME = GeoPoint.of(12.6700, -7.9900);

    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;

    UUID driverId;
    DeliveryTask task;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        var scenario = new DispatchScenario(accounts, seed);
        driverId = scenario.approvedDriver();
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(UUID.randomUUID(), Instant.now());
        dispatch.createTaskFor(event);
        task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        deliveries.advance(driverId, task.id(), DeliveryStatus.ASSIGNED);
    }

    @Test
    void aRiderCannotMarkArrivedAtTheRestaurantFromAKilometreAway() {
        assertThatThrownBy(() -> deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("NOT_AT_PICKUP"));
        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_VENDOR);
    }

    @Test
    void aRiderAtTheRestaurantAndThenAtTheCustomerCanMarkArrivedAtBoth() {
        presence.reportLocation(driverId, fixes.at(RESTAURANT));
        deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);
        deliveries.advance(driverId, task.id(), DeliveryStatus.ARRIVED_AT_VENDOR);
        deliveries.advance(driverId, task.id(), DeliveryStatus.PICKED_UP);

        assertThatThrownBy(() -> deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_CUSTOMER))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("NOT_AT_DROPOFF"));

        presence.reportLocation(driverId, fixes.at(CUSTOMER_HOME));
        deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_CUSTOMER);

        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
    }
}
