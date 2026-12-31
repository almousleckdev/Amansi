package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryOffer;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.OfferStatus;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.DriverFixes;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.data.redis.core.StringRedisTemplate;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

import static com.amansi.testsupport.DispatchScenario.FAR_AWAY;
import static com.amansi.testsupport.MutableClockConfiguration.START;
import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static com.amansi.testsupport.DispatchScenario.THREE_KM_AWAY;
import static com.amansi.testsupport.DispatchScenario.TWO_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.awaitility.Awaitility.await;

@SpringBootTest
@Import(MutableClockConfiguration.class)
class DispatchFlowIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired MutableClock clock;
    @Autowired DispatchService dispatch;
    @Autowired DispatchJob job;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    final DriverFixes fixes = new DriverFixes(() -> clock);
    @Autowired CustomerDeliveryService customerDeliveries;
    @Autowired AdminDeliveryService admin;
    @Autowired DriverAvailabilityService availability;
    @Autowired DriverAccountRepository accounts;
    @Autowired DriverLocationStore locations;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DeliveryOfferRepository offers;
    @Autowired DeliveryAssignmentRepository assignmentRecords;
    @Autowired StringRedisTemplate redis;

    StorefrontSeed seed;
    DispatchScenario scenario;
    UUID customer;

    @BeforeEach
    void reset() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        scenario = new DispatchScenario(accounts, seed);
        customer = UUID.randomUUID();
        clock.advance(Duration.between(clock.instant(), START));
    }

    @AfterEach
    void clearAdmin() {
        AdminActorContext.clear();
    }

    private UUID onlineDriverAt(GeoPoint point) {
        var driver = scenario.approvedDriver();
        presence.goOnline(driver, fixes.at(point));
        return driver;
    }

    private DeliveryTask readyTask() {
        var event = scenario.readyOrder(customer, clock.instant());
        dispatch.createTaskFor(event);
        return tasks.findByOrderId(event.orderId()).orElseThrow();
    }

    private UUID pendingOfferDriver(DeliveryTask task) {
        return offers.driversOfferedTo(task.id()).stream()
            .filter(driver -> deliveries.currentOffer(driver).isPresent())
            .findFirst().orElseThrow();
    }

    private DriverOfferView offerOf(UUID driver) {
        return deliveries.currentOffer(driver).orElseThrow();
    }

    private DeliveryTask accept(UUID driver) {
        return dispatch.acceptOffer(driver, offerOf(driver).offer().id());
    }

    private DeliveryTask reload(DeliveryTask task) {
        return tasks.findById(task.id()).orElseThrow();
    }

    private void driveToCustomer(UUID driver, DeliveryTask task) {
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
                DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER)) {
            deliveries.advance(driver, task.id(), step);
        }
    }

    @Test
    void aReadyOrderIsOfferedToTheNearestOnlineDriverWithinTheRadius() {
        var near = onlineDriverAt(ONE_KM_AWAY);
        var farther = onlineDriverAt(THREE_KM_AWAY);

        var task = readyTask();

        assertThat(deliveries.currentOffer(near)).isPresent();
        assertThat(deliveries.currentOffer(farther)).isEmpty();
        var view = offerOf(near);
        assertThat(view.offer().status()).isEqualTo(OfferStatus.PENDING);
        assertThat(view.offer().expiresAt()).isEqualTo(clock.instant().plusSeconds(30));
        assertThat(view.toPickup().distanceMeters()).isBetween(950L, 1050L);
        assertThat(view.task().id()).isEqualTo(task.id());
        assertThat(view.task().driverEarning().amountMinorUnits()).isEqualTo(1850);
        assertThat(reload(task).offersMade()).isEqualTo(1);
    }

    @Test
    void driversOutsideTheRadiusOfflineOrSilentAreNeverOffered() {
        var outside = onlineDriverAt(FAR_AWAY);
        var offline = onlineDriverAt(ONE_KM_AWAY);
        presence.goOffline(offline);
        var silent = onlineDriverAt(ONE_KM_AWAY);
        redis.delete("dispatch:driver-position:" + silent);
        var pending = scenario.pendingDriver();

        readyTask();

        assertThat(List.of(outside, offline, silent, pending))
            .allSatisfy(driver -> assertThat(deliveries.currentOffer(driver)).isEmpty());
    }

    @Test
    void creatingTheTaskTwiceForTheSameOrderKeepsOneTask() {
        var event = scenario.readyOrder(customer, clock.instant());

        dispatch.createTaskFor(event);
        dispatch.createTaskFor(event);

        assertThat(tasks.findByOrderId(event.orderId())).isPresent();
        assertThat(tasks.findUnassignedIds()).hasSize(1);
    }

    @Test
    void aDriverHoldingAnOfferIsNotOfferedASecondTask() {
        var only = onlineDriverAt(ONE_KM_AWAY);
        var first = readyTask();
        var second = readyTask();

        assertThat(offerOf(only).task().id()).isEqualTo(first.id());
        assertThat(reload(second).offersMade()).isZero();
    }

    @Test
    void decliningPassesTheOfferToTheNextNearestDriverAndNeverBackToTheSameOne() {
        var nearest = onlineDriverAt(ONE_KM_AWAY);
        var next = onlineDriverAt(TWO_KM_AWAY);
        var task = readyTask();

        dispatch.declineOffer(nearest, offerOf(nearest).offer().id());

        assertThat(deliveries.currentOffer(nearest)).isEmpty();
        assertThat(offerOf(next).task().id()).isEqualTo(task.id());
        assertThat(reload(task).offersMade()).isEqualTo(2);
    }

    @Test
    void aTaskThatIsDeclinedThreeTimesFailsDispatchAndWaitsForAnAdmin() {
        var drivers = List.of(onlineDriverAt(ONE_KM_AWAY), onlineDriverAt(TWO_KM_AWAY), onlineDriverAt(THREE_KM_AWAY));
        var task = readyTask();

        for (var driver : drivers) {
            dispatch.declineOffer(driver, offerOf(driver).offer().id());
        }

        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.DISPATCH_FAILED);
        assertThat(reload(task).offersMade()).isEqualTo(3);
    }

    @Test
    void anOfferThatIsNotAnsweredExpiresAndMovesToTheNextDriver() {
        var first = onlineDriverAt(ONE_KM_AWAY);
        var second = onlineDriverAt(TWO_KM_AWAY);
        var task = readyTask();

        clock.advance(Duration.ofSeconds(31));
        job.runOnce();

        assertThat(deliveries.currentOffer(first)).isEmpty();
        assertThat(offerOf(second).task().id()).isEqualTo(task.id());
    }

    @Test
    void acceptingAnExpiredOfferIsRefusedAsNoLongerAvailable() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        readyTask();
        var offerId = offerOf(driver).offer().id();

        clock.advance(Duration.ofSeconds(31));

        assertThatThrownBy(() -> dispatch.acceptOffer(driver, offerId))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("OFFER_NO_LONGER_AVAILABLE"));
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
    }

    @Test
    void aTaskWithNoDriverAtAllFailsAfterTheNoDriverTimeout() {
        var task = readyTask();
        job.runOnce();
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.UNASSIGNED);

        clock.advance(Duration.ofMinutes(11));
        job.runOnce();

        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.DISPATCH_FAILED);
    }

    @Test
    void aDriverWhoComesOnlineLaterIsOfferedTheWaitingTask() {
        var task = readyTask();
        var late = onlineDriverAt(ONE_KM_AWAY);

        job.runOnce();

        assertThat(offerOf(late).task().id()).isEqualTo(task.id());
    }

    @Test
    void acceptingClaimsTheDriverAndAssignsTheTask() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();

        var assigned = accept(driver);

        assertThat(assigned.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(assigned.driverId()).isEqualTo(driver);
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ON_DELIVERY);
        assertThat(deliveries.currentOffer(driver)).isEmpty();
        assertThat(deliveries.currentDelivery(driver)).hasValueSatisfying(
            view -> assertThat(view.task().id()).isEqualTo(task.id()));
    }

    @Test
    void anOfferCannotBeAcceptedByAnotherDriver() {
        var owner = onlineDriverAt(ONE_KM_AWAY);
        var other = onlineDriverAt(TWO_KM_AWAY);
        readyTask();
        var offerId = offerOf(owner).offer().id();

        assertThatThrownBy(() -> dispatch.acceptOffer(other, offerId)).isInstanceOf(ResourceNotFoundException.class);
        assertThat(availability.availabilityOf(other)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
    }

    @Test
    void twoSimultaneousAcceptsOfTheSameOfferAssignTheDeliveryOnceAndAnswerTheSame() throws Exception {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        var offerId = offerOf(driver).offer().id();

        var outcomes = runConcurrently(
            () -> dispatch.acceptOffer(driver, offerId).status(),
            () -> dispatch.acceptOffer(driver, offerId).status());

        assertThat(outcomes).hasSize(2).allMatch(ConcurrentOutcome::succeeded);
        assertThat(seed.assignmentCount(task.id())).isEqualTo(1);
        assertThat(reload(task).driverId()).isEqualTo(driver);
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.ASSIGNED);
    }

    @Test
    void aDriverCanNeverHoldTwoDeliveriesEvenWhenTwoOffersAreAcceptedAtOnce() throws Exception {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var firstTask = readyTask();
        var secondTask = readyTask();
        var firstOffer = offerOf(driver).offer().id();
        var secondOffer = DeliveryOffer.make(secondTask.id(), driver, 1000, clock.instant(), Duration.ofSeconds(30));
        offers.insert(secondOffer);
        var secondOfferId = secondOffer.id();

        var outcomes = runConcurrently(
            () -> dispatch.acceptOffer(driver, firstOffer).id(),
            () -> dispatch.acceptOffer(driver, secondOfferId).id());

        assertThat(outcomes.stream().filter(ConcurrentOutcome::succeeded)).hasSize(1);
        assertThat(outcomes.stream().filter(outcome -> !outcome.succeeded()))
            .allSatisfy(outcome -> assertThat(outcome.error()).isInstanceOf(ConflictException.class));
        var assigned = List.of(reload(firstTask), reload(secondTask)).stream()
            .filter(task -> task.status() == DeliveryStatus.ASSIGNED).toList();
        assertThat(assigned).hasSize(1);
        assertThat(deliveries.currentDelivery(driver)).isPresent();
    }

    @Test
    void theDriverStepsThroughTheDeliveryAndTheRightCodeCompletesIt() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var event = scenario.readyOrder(customer, clock.instant());
        dispatch.createTaskFor(event);
        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        accept(driver);

        driveToCustomer(driver, task);
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);

        var wrong = deliveries.complete(driver, task.id(), "0000".equals(task.deliveryCode()) ? "1111" : "0000");
        assertThat(wrong).isEqualTo(CompletionResult.WRONG_CODE);
        assertThat(seed.orderStatus(event.orderId())).isEqualTo("READY_FOR_PICKUP");

        var right = deliveries.complete(driver, task.id(), task.deliveryCode());

        assertThat(right).isEqualTo(CompletionResult.DELIVERED);
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(seed.orderStatus(event.orderId())).isEqualTo("DELIVERED");
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
        assertThat(deliveries.currentDelivery(driver)).isEmpty();
        var history = deliveries.history(driver, Set.of(AssignmentOutcome.DELIVERED), new PageRequest(0, 10));
        assertThat(history.total()).isEqualTo(1);
        assertThat(history.items().getFirst().entry().task().id()).isEqualTo(task.id());
    }

    @Test
    void tooManyWrongCodesLockTheDeliveryAndTheRightCodeNoLongerWorks() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        var wrongCode = "0000".equals(task.deliveryCode()) ? "1111" : "0000";

        for (var attempt = 1; attempt < 3; attempt++) {
            assertThat(deliveries.complete(driver, task.id(), wrongCode)).isEqualTo(CompletionResult.WRONG_CODE);
        }
        assertThat(deliveries.complete(driver, task.id(), wrongCode)).isEqualTo(CompletionResult.LOCKED);
        assertThat(deliveries.complete(driver, task.id(), task.deliveryCode())).isEqualTo(CompletionResult.LOCKED);

        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
        assertThat(seed.orderStatus(task.orderId())).isEqualTo("READY_FOR_PICKUP");
    }

    private DeliveryTask lockedAtCustomer(UUID driver) {
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        var wrongCode = "0000".equals(task.deliveryCode()) ? "1111" : "0000";
        for (var attempt = 1; attempt < 3; attempt++) {
            deliveries.complete(driver, task.id(), wrongCode);
        }
        assertThat(deliveries.complete(driver, task.id(), wrongCode)).isEqualTo(CompletionResult.LOCKED);
        return reload(task);
    }

    @Test
    void anAdminCanUnlockALockedDeliveryAndTheRiderCanThenFinishWithTheRightCode() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = lockedAtCustomer(driver);
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);

        var unlocked = admin.unlockDeliveryCode(task.id(), "Customer confirmed the code by phone");

        assertThat(unlocked.deliveryCodeFailures()).isZero();
        assertThat(unlocked.status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
        assertThat(deliveries.complete(driver, task.id(), task.deliveryCode())).isEqualTo(CompletionResult.DELIVERED);
    }

    @Test
    void anAdminCannotUnlockADeliveryThatIsNotLocked() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        asAdmin(Permission.DELIVERY_MANAGE);

        assertThatThrownBy(() -> admin.unlockDeliveryCode(task.id(), "no reason"))
            .isInstanceOf(ConflictException.class);
    }

    @Test
    void anAdminCanForceCompleteALockedDeliveryWhichFreesTheRiderAndDeliversTheOrder() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = lockedAtCustomer(driver);
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);

        var completed = admin.forceComplete(task.id(), "Customer confirmed receipt by phone");

        assertThat(completed.status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
        assertThat(deliveries.currentDelivery(driver)).isEmpty();
        assertThat(seed.orderStatus(task.orderId())).isEqualTo("DELIVERED");
        var history = deliveries.history(driver, Set.of(AssignmentOutcome.DELIVERED), new PageRequest(0, 10));
        assertThat(history.total()).isEqualTo(1);
    }

    @Test
    void unlockingAndForceCompletingNeedTheDeliveryManagePermission() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = lockedAtCustomer(driver);
        asAdmin(Permission.DELIVERY_READ);

        assertThatThrownBy(() -> admin.unlockDeliveryCode(task.id(), "reason"))
            .isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> admin.forceComplete(task.id(), "reason"))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void anAdminCanSendOffersAgainForADeliveryStillWaitingForARider() {
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);
        var task = readyTask();
        clock.advance(Duration.ofMinutes(5));
        var driver = onlineDriverAt(ONE_KM_AWAY);

        var again = admin.redispatch(task.id());

        assertThat(again.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(deliveries.currentOffer(driver)).isPresent();
    }

    @Test
    void anAdminCanAssignARiderToADeliveryStillWaitingAndItsPendingOfferIsWithdrawn() {
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);
        var offered = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        assertThat(deliveries.currentOffer(offered)).isPresent();
        var chosen = onlineDriverAt(TWO_KM_AWAY);

        var assigned = admin.assignManually(task.id(), chosen);

        assertThat(assigned.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(assigned.driverId()).isEqualTo(chosen);
        assertThat(deliveries.currentOffer(offered)).isEmpty();
        assertThat(deliveries.currentDelivery(chosen)).isPresent();
    }

    @Test
    void aFinishedDeliveryCanBeRemovedFromTheRidersListWithoutTouchingTheirEarnings() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        deliveries.complete(driver, task.id(), task.deliveryCode());
        var delivered = Set.of(AssignmentOutcome.DELIVERED);
        assertThat(deliveries.history(driver, delivered, new PageRequest(0, 10)).total()).isEqualTo(1);

        deliveries.removeFromHistory(driver, task.id());
        deliveries.removeFromHistory(driver, task.id());

        assertThat(deliveries.history(driver, delivered, new PageRequest(0, 10)).total()).isZero();
        var totals = assignmentRecords.deliveredBetween(driver, clock.instant().minus(Duration.ofDays(1)), clock.instant().plus(Duration.ofHours(1)));
        assertThat(totals.deliveries()).isEqualTo(1);
    }

    @Test
    void aDeliveryTheRiderGaveUpCanAlsoBeRemoved() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        deliveries.release(driver, task.id(), "Flat tyre");
        var released = Set.of(AssignmentOutcome.RELEASED);
        assertThat(deliveries.history(driver, released, new PageRequest(0, 10)).total()).isEqualTo(1);

        deliveries.removeFromHistory(driver, task.id());

        assertThat(deliveries.history(driver, released, new PageRequest(0, 10)).total()).isZero();
    }

    @Test
    void aDeliveryInProgressCannotBeRemovedAndSomeoneElsesOrMissingOnesAreNotFound() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var stranger = scenario.approvedDriver();
        var task = readyTask();
        accept(driver);

        assertThatThrownBy(() -> deliveries.removeFromHistory(driver, task.id()))
            .isInstanceOfSatisfying(ConflictException.class,
                conflict -> assertThat(conflict.code()).isEqualTo("DELIVERY_NOT_REMOVABLE"));
        assertThatThrownBy(() -> deliveries.removeFromHistory(stranger, task.id()))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> deliveries.removeFromHistory(driver, UUID.randomUUID()))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void anotherDriverCannotSeeOrAdvanceTheDelivery() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var stranger = onlineDriverAt(TWO_KM_AWAY);
        var task = readyTask();
        accept(driver);

        assertThatThrownBy(() -> deliveries.delivery(stranger, task.id())).isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> deliveries.advance(stranger, task.id(), DeliveryStatus.ASSIGNED))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.ASSIGNED);
    }

    @Test
    void releasingBeforePickupOffersTheTaskToAnotherDriverAndNeverTheSameOne() {
        var first = onlineDriverAt(ONE_KM_AWAY);
        var second = onlineDriverAt(TWO_KM_AWAY);
        var task = readyTask();
        accept(first);
        deliveries.advance(first, task.id(), DeliveryStatus.ASSIGNED);

        deliveries.release(first, task.id(), "Flat tyre");

        assertThat(availability.availabilityOf(first)).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
        assertThat(deliveries.currentDelivery(first)).isEmpty();
        assertThat(deliveries.currentOffer(first)).isEmpty();
        assertThat(offerOf(second).task().id()).isEqualTo(task.id());
        var released = deliveries.history(first, Set.of(AssignmentOutcome.RELEASED), new PageRequest(0, 10));
        assertThat(released.items()).hasSize(1);
        assertThat(released.items().getFirst().entry().releaseReason()).isEqualTo("Flat tyre");
    }

    @Test
    void releasingAfterPickupIsRefusedAndKeepsTheDriverOnTheDelivery() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR)) {
            deliveries.advance(driver, task.id(), step);
        }

        assertThatThrownBy(() -> deliveries.release(driver, task.id(), "Changed my mind"))
            .isInstanceOf(ConflictException.class);
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.PICKED_UP);
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ON_DELIVERY);
    }

    @Test
    void aReleaseNeedsAReason() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);

        assertThatThrownBy(() -> deliveries.release(driver, task.id(), "  "))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aDriverOnADeliveryCannotGoOfflineAndIsNotOfferedAnythingElse() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        readyTask();

        assertThatThrownBy(() -> presence.goOffline(driver)).isInstanceOf(ConflictException.class);
        assertThat(deliveries.currentOffer(driver)).isEmpty();
        assertThat(reload(task).driverId()).isEqualTo(driver);
    }

    @Test
    void onlyAnApprovedDriverCanGoOnlineAndLocationNeedsOnline() {
        var pending = scenario.pendingDriver();
        var approved = scenario.approvedDriver();

        assertThatThrownBy(() -> presence.goOnline(pending, fixes.at(ONE_KM_AWAY)))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("DRIVER_NOT_APPROVED"));
        assertThatThrownBy(() -> presence.reportLocation(approved, fixes.at(ONE_KM_AWAY)))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("DRIVER_OFFLINE"));

        var online = presence.goOnline(approved, fixes.at(ONE_KM_AWAY));
        assertThat(online.availability()).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
        assertThat(online.reachable()).isTrue();

        var moved = presence.reportLocation(approved, fixes.at(TWO_KM_AWAY));
        assertThat(moved.position().point()).isEqualTo(TWO_KM_AWAY);

        var offline = presence.goOffline(approved);
        assertThat(offline.availability()).isEqualTo(DriverAvailability.OFFLINE);
        assertThat(offline.reachable()).isFalse();
        assertThat(locations.positionOf(approved)).isEmpty();
    }

    @Test
    void goingOnlineTwiceIsHarmless() {
        var driver = onlineDriverAt(ONE_KM_AWAY);

        assertThat(presence.goOnline(driver, fixes.at(TWO_KM_AWAY)).availability()).isEqualTo(DriverAvailability.ONLINE_AVAILABLE);
    }

    @Test
    void anAdminCanRedispatchAFailedTaskWhichResetsItsOffers() {
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);
        var task = readyTask();
        clock.advance(Duration.ofMinutes(11));
        job.runOnce();
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.DISPATCH_FAILED);
        assertThat(admin.list(Set.of(DeliveryStatus.DISPATCH_FAILED), new PageRequest(0, 10)).items()).hasSize(1);
        var driver = onlineDriverAt(ONE_KM_AWAY);

        var redispatched = admin.redispatch(task.id());

        assertThat(redispatched.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(offerOf(driver).task().id()).isEqualTo(task.id());
        assertThat(reload(task).offersMade()).isEqualTo(1);
    }

    @Test
    void anAdminCanAssignAFailedTaskToAnAvailableDriver() {
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);
        var task = readyTask();
        clock.advance(Duration.ofMinutes(11));
        job.runOnce();
        var driver = onlineDriverAt(THREE_KM_AWAY);

        var assigned = admin.assignManually(task.id(), driver);

        assertThat(assigned.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(assigned.driverId()).isEqualTo(driver);
        assertThat(availability.availabilityOf(driver)).isEqualTo(DriverAvailability.ON_DELIVERY);
        assertThat(deliveries.currentDelivery(driver)).isPresent();
    }

    @Test
    void anAdminCannotAssignADriverWhoIsNotAvailableOrATaskThatHasNotFailed() {
        asAdmin(Permission.DELIVERY_READ, Permission.DELIVERY_MANAGE);
        var task = readyTask();
        var offline = scenario.approvedDriver();

        assertThatThrownBy(() -> admin.assignManually(task.id(), offline)).isInstanceOf(ConflictException.class);
        clock.advance(Duration.ofMinutes(11));
        job.runOnce();
        assertThatThrownBy(() -> admin.assignManually(task.id(), offline))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("DRIVER_NOT_AVAILABLE"));
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.DISPATCH_FAILED);
    }

    @Test
    void adminDeliveryOperationsNeedTheirPermissions() {
        var task = readyTask();
        asAdmin(Permission.ORDER_READ);

        assertThatThrownBy(() -> admin.list(Set.of(), new PageRequest(0, 10))).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> admin.get(task.id())).isInstanceOf(AuthorizationDeniedException.class);

        asAdmin(Permission.DELIVERY_READ);
        assertThat(admin.get(task.id()).id()).isEqualTo(task.id());
        assertThatThrownBy(() -> admin.redispatch(task.id())).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> admin.assignManually(task.id(), UUID.randomUUID()))
            .isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void theCustomerSeesTheCodeAndTheDriverOnlyOnceAssignedAndNeverAnotherCustomersDelivery() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();

        var waiting = customerDeliveries.trackingOf(customer, task.orderId());
        assertThat(waiting.deliveryCode()).isNull();
        assertThat(waiting.driver()).isNull();

        accept(driver);
        presence.reportLocation(driver, fixes.at(TWO_KM_AWAY));

        var assigned = customerDeliveries.trackingOf(customer, task.orderId());
        assertThat(assigned.deliveryCode()).isEqualTo(task.deliveryCode());
        assertThat(assigned.driverPosition().point()).isEqualTo(TWO_KM_AWAY);
        assertThat(assigned.task().status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThatThrownBy(() -> customerDeliveries.trackingOf(UUID.randomUUID(), task.orderId()))
            .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> customerDeliveries.trackingOf(customer, UUID.randomUUID()))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void afterDeliveryTheCustomerNoLongerSeesTheCode() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        deliveries.complete(driver, task.id(), task.deliveryCode());

        var view = customerDeliveries.trackingOf(customer, task.orderId());

        assertThat(view.task().status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(view.deliveryCode()).isNull();
    }

    @Test
    void theLiveDistanceToTheNextStopFollowsTheDriversPosition() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);

        var toRestaurant = deliveries.delivery(driver, task.id()).remaining();
        assertThat(toRestaurant.distanceMeters()).isBetween(950L, 1050L);

        presence.reportLocation(driver, fixes.at(TWO_KM_AWAY));
        assertThat(deliveries.delivery(driver, task.id()).remaining().distanceMeters()).isBetween(1950L, 2050L);

        for (var step : List.of(
                DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR)) {
            deliveries.advance(driver, task.id(), step);
        }
        var toCustomer = deliveries.delivery(driver, task.id()).remaining();
        assertThat(toCustomer.distanceMeters()).isEqualTo(
            TWO_KM_AWAY.distanceMetersTo(GeoPoint.of(12.6700, -7.9900)));
    }

    private void asAdmin(Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permissions)));
    }

    @SafeVarargs
    private static List<ConcurrentOutcome> runConcurrently(Callable<Object>... actions) throws Exception {
        var executor = Executors.newFixedThreadPool(actions.length);
        var ready = new CountDownLatch(actions.length);
        var go = new CountDownLatch(1);
        try {
            var futures = new ArrayList<Future<ConcurrentOutcome>>();
            for (var action : actions) {
                futures.add(executor.submit(() -> {
                    ready.countDown();
                    go.await();
                    try {
                        return new ConcurrentOutcome(action.call(), null);
                    } catch (Throwable error) {
                        return new ConcurrentOutcome(null, error);
                    }
                }));
            }
            ready.await();
            go.countDown();
            var outcomes = new ArrayList<ConcurrentOutcome>();
            for (var future : futures) {
                outcomes.add(future.get());
            }
            return outcomes;
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void anOfferAcceptedAgainAfterALostAnswerIsStillTheirDelivery() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        var offerId = offerOf(driver).offer().id();
        dispatch.acceptOffer(driver, offerId);
        clock.advance(Duration.ofMinutes(5));

        var again = dispatch.acceptOffer(driver, offerId);

        assertThat(again.id()).isEqualTo(task.id());
        assertThat(again.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(seed.assignmentCount(task.id())).isEqualTo(1);
    }

    @Test
    void anAcceptedOfferNoLongerAnswersOnceTheRiderGaveTheDeliveryUp() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        var offerId = offerOf(driver).offer().id();
        dispatch.acceptOffer(driver, offerId);
        deliveries.release(driver, task.id(), "Flat tyre");

        assertThatThrownBy(() -> dispatch.acceptOffer(driver, offerId))
            .isInstanceOfSatisfying(ConflictException.class,
                refused -> assertThat(refused.code()).isEqualTo("OFFER_NO_LONGER_AVAILABLE"));
        assertThat(reload(task).driverId()).isNull();
    }

    @Test
    void aStepSentAgainMovesTheDeliveryOnce() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var task = readyTask();
        accept(driver);
        deliveries.advance(driver, task.id(), DeliveryStatus.ASSIGNED);

        var again = deliveries.advance(driver, task.id(), DeliveryStatus.ASSIGNED);

        assertThat(again.task().status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_VENDOR);
        assertThat(reload(task).version()).isEqualTo(again.task().version());
        deliveries.advance(driver, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);
        for (var refusedStep : List.of(DeliveryStatus.ASSIGNED, DeliveryStatus.PICKED_UP)) {
            assertThatThrownBy(() -> deliveries.advance(driver, task.id(), refusedStep))
                .isInstanceOfSatisfying(ConflictException.class,
                    refused -> assertThat(refused.code()).isEqualTo("DELIVERY_STATE_CONFLICT"));
        }
        assertThat(reload(task).status()).isEqualTo(DeliveryStatus.ARRIVED_AT_VENDOR);
    }

    @Test
    void aDeliveryCompletedAgainStaysCompletedAndIsPaidOnce() {
        var driver = onlineDriverAt(ONE_KM_AWAY);
        var other = onlineDriverAt(TWO_KM_AWAY);
        var task = readyTask();
        accept(driver);
        driveToCustomer(driver, task);
        deliveries.complete(driver, task.id(), task.deliveryCode());
        var completed = reload(task);

        assertThat(deliveries.complete(driver, task.id(), "wrong")).isEqualTo(CompletionResult.DELIVERED);

        assertThat(reload(task).version()).isEqualTo(completed.version());
        assertThat(reload(task).deliveryCodeFailures()).isZero();
        await().untilAsserted(() -> assertThat(seed.earningCount(task.id())).isEqualTo(1));
        assertThatThrownBy(() -> deliveries.complete(other, task.id(), task.deliveryCode()))
            .isInstanceOf(ResourceNotFoundException.class);
    }
}
