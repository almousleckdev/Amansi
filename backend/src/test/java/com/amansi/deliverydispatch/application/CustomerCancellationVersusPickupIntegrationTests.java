package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.OrderService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.ConflictException;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
@ActiveProfiles("test")
class CustomerCancellationVersusPickupIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired OrderService orders;
    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverAvailabilityService availability;

    StorefrontSeed seed;
    UUID customerId;
    UUID driverId;
    DeliveryTask task;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        var scenario = new DispatchScenario(accounts, seed);
        customerId = UUID.randomUUID();
        driverId = scenario.approvedDriver();
        presence.goOnline(driverId, fixes.at(ONE_KM_AWAY));
        var event = scenario.readyOrder(customerId, Instant.now());
        dispatch.createTaskFor(event);
        task = tasks.findByOrderId(event.orderId()).orElseThrow();
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
    }

    @AfterEach
    void clearActor() {
        AuthenticatedActorContext.clear();
    }

    private void cancelAsCustomer() {
        AuthenticatedActorContext.set(new AuthenticatedToken(customerId, ActorType.CUSTOMER, TokenPurpose.ACCESS));
        orders.cancel(customerId, task.orderId(), "Changed my mind");
    }

    private void advanceThrough(DeliveryStatus... steps) {
        for (var step : steps) {
            deliveries.advance(driverId, task.id(), step);
        }
    }

    @Test
    void aCustomerCanCancelWhileTheRiderIsStillOnTheWayToTheRestaurant() {
        advanceThrough(DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR);

        cancelAsCustomer();

        assertThat(seed.orderStatus(task.orderId())).isEqualTo("CANCELLED");
        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.CANCELLED);
        assertThat(availability.availabilityOf(driverId)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
    }

    @Test
    void aCustomerCannotCancelOnceTheRiderHasPickedUpTheOrder() {
        advanceThrough(DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR);

        assertThatThrownBy(this::cancelAsCustomer)
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("ORDER_ALREADY_PICKED_UP"));

        assertThat(seed.orderStatus(task.orderId())).isEqualTo("READY_FOR_PICKUP");
        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.PICKED_UP);
        assertThat(availability.availabilityOf(driverId)).isEqualTo(DriverAvailability.ON_DELIVERY);
    }
}
