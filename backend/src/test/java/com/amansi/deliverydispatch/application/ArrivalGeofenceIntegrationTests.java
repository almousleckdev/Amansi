package com.amansi.deliverydispatch.application;

import java.util.Set;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.context.annotation.Import;
import org.junit.jupiter.api.AfterEach;
import com.amansi.testsupport.InMemoryDocumentStorageConfiguration;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.deliverydispatch.domain.DeliveryCustomerDataEraser;
import com.amansi.deliverydispatch.domain.CompletionResult;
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
import static org.awaitility.Awaitility.await;

@SpringBootTest(properties = "amansi.dispatch.arrival-radius-meters=200")
@ActiveProfiles("test")
@Import(InMemoryDocumentStorageConfiguration.class)
class ArrivalGeofenceIntegrationTests extends PostgresRedisIntegrationTest {

    private static final GeoPoint CUSTOMER_HOME = GeoPoint.of(12.6700, -7.9900);

    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired Clock clock;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired ArrivalProofService arrivalProofs;
    @Autowired DeliveryCustomerDataEraser eraser;

    StorefrontSeed seed;
    UUID driverId;
    DeliveryTask task;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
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

    @AfterEach
    void clearAdmin() {
        AdminActorContext.clear();
    }

    private void asAdmin(Permission permission) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permission)));
    }

    private static MockMultipartFile photo() {
        return new MockMultipartFile("photo", "door.jpg", "image/jpeg", new byte[] {1, 2, 3});
    }

    private String wrongCode() {
        return "0000".equals(task.deliveryCode()) ? "1111" : "0000";
    }

    private void leaveForTheCustomer() {
        presence.reportLocation(driverId, fixes.at(RESTAURANT));
        deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);
        deliveries.advance(driverId, task.id(), DeliveryStatus.ARRIVED_AT_VENDOR);
        deliveries.advance(driverId, task.id(), DeliveryStatus.PICKED_UP);
    }

    @Test
    void aRiderTheAppPlacesFarAwayFinishesWithAPhotoAndTheCustomersCode() {
        leaveForTheCustomer();

        var result = arrivalProofs.completeWithProof(driverId, task.id(), task.deliveryCode(), photo());

        assertThat(result).isEqualTo(CompletionResult.DELIVERED);
        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(seed.orderStatus(task.orderId())).isEqualTo("DELIVERED");
        asAdmin(Permission.DELIVERY_READ);
        var proof = arrivalProofs.proofOf(task.id()).orElseThrow();
        assertThat(proof.photoUrl()).endsWith("?signed=true");
        assertThat(proof.distanceMeters()).isEqualTo(RESTAURANT.distanceMetersTo(CUSTOMER_HOME));
    }

    @Test
    void aWrongCodeWithAPhotoKeepsTheDeliveryOpenAndStoresNoProof() {
        leaveForTheCustomer();

        var result = arrivalProofs.completeWithProof(driverId, task.id(), wrongCode(), photo());

        assertThat(result).isEqualTo(CompletionResult.WRONG_CODE);
        var open = tasks.findById(task.id()).orElseThrow();
        assertThat(open.status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_CUSTOMER);
        assertThat(open.deliveryCodeFailures()).isEqualTo(1);
        asAdmin(Permission.DELIVERY_READ);
        assertThat(arrivalProofs.proofOf(task.id())).isEmpty();
    }

    @Test
    void theRightCodeWithoutARealPhotoIsRefused() {
        leaveForTheCustomer();
        var empty = new MockMultipartFile("photo", "door.jpg", "image/jpeg", new byte[0]);

        assertThatThrownBy(() -> arrivalProofs.completeWithProof(driverId, task.id(), task.deliveryCode(), empty))
            .isInstanceOf(DomainException.class);
        assertThat(tasks.findById(task.id()).orElseThrow().status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_CUSTOMER);
    }

    @Test
    void anotherRiderCannotFinishTheDeliveryWithProof() {
        leaveForTheCustomer();

        assertThatThrownBy(() ->
            arrivalProofs.completeWithProof(UUID.randomUUID(), task.id(), task.deliveryCode(), photo()))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void theProofNeedsTheDeliveryPermissionAndIsErasedWithTheCustomer() {
        leaveForTheCustomer();
        arrivalProofs.completeWithProof(driverId, task.id(), task.deliveryCode(), photo());
        asAdmin(Permission.ORDER_READ);
        assertThatThrownBy(() -> arrivalProofs.proofOf(task.id())).isInstanceOf(AuthorizationDeniedException.class);

        eraser.eraseFor(task.customerId());

        asAdmin(Permission.DELIVERY_READ);
        assertThat(arrivalProofs.proofOf(task.id())).isEmpty();
    }

    @Test
    void aProofSentAgainKeepsTheFirstPhotoAndTheCompletedDelivery() {
        leaveForTheCustomer();
        arrivalProofs.completeWithProof(driverId, task.id(), task.deliveryCode(), photo());
        asAdmin(Permission.DELIVERY_READ);
        var recorded = arrivalProofs.proofOf(task.id()).orElseThrow();

        var again = arrivalProofs.completeWithProof(driverId, task.id(), wrongCode(), photo());

        assertThat(again).isEqualTo(CompletionResult.DELIVERED);
        assertThat(arrivalProofs.proofOf(task.id())).contains(recorded);
        await().untilAsserted(() -> assertThat(seed.earningCount(task.id())).isEqualTo(1));
    }

    @Test
    void anArrivalSentAgainNeedsNoSecondLocationCheck() {
        presence.reportLocation(driverId, fixes.at(RESTAURANT));
        deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);
        presence.reportLocation(driverId, fixes.at(ONE_KM_AWAY));

        var again = deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);

        assertThat(again.task().status()).isEqualTo(DeliveryStatus.ARRIVED_AT_VENDOR);
    }
}
