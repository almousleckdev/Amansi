package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;

import java.time.Duration;
import java.util.EnumSet;
import java.util.UUID;

import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.CODE;
import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.NOW;
import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.arrivedAtCustomer;
import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.assignedTask;
import static com.amansi.deliverydispatch.domain.DeliveryTaskFixtures.newTask;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DeliveryTaskTests {

    private final UUID driver = UUID.randomUUID();

    @Test
    void aNewTaskIsUnassignedWithNoOffersAndTheEarningIsTheFeeMinusTheDriverFee() {
        var task = newTask();

        assertThat(task.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(task.driverId()).isNull();
        assertThat(task.offersMade()).isZero();
        assertThat(task.deliveryCodeFailures()).isZero();
        assertThat(task.driverEarning()).isEqualTo(Money.of(1850, CurrencyCode.XOF));
        assertThat(task.deliveryFee()).isEqualTo(Money.of(2000, CurrencyCode.XOF));
    }

    @Test
    void theEarningNeverGoesBelowZero() {
        var task = DeliveryTask.create(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "AMS-ABCDEFGH", CODE,
            newTask().pickup(), newTask().dropoff(), 1, 1000, Money.of(100, CurrencyCode.XOF),
            Money.of(150, CurrencyCode.XOF), NOW);

        assertThat(task.driverEarning()).isEqualTo(Money.zero(CurrencyCode.XOF));
    }

    @Test
    void assigningRecordsTheDriverAndTheTime() {
        var task = newTask();

        task.assignTo(driver, NOW.plusSeconds(5));

        assertThat(task.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(task.driverId()).isEqualTo(driver);
        assertThat(task.isAssignedTo(driver)).isTrue();
        assertThat(task.isAssignedTo(UUID.randomUUID())).isFalse();
        assertThat(task.reachedAt(DeliveryStatus.ASSIGNED)).isEqualTo(NOW.plusSeconds(5));
    }

    @Test
    void aTaskCanOnlyBeAssignedWhileUnassigned() {
        var task = assignedTask(driver);

        assertThatThrownBy(() -> task.assignTo(UUID.randomUUID(), NOW)).isInstanceOf(ConflictException.class);
        assertThat(task.driverId()).isEqualTo(driver);
    }

    @Test
    void theDriverMovesThroughEveryStepInOrder() {
        var task = assignedTask(driver);
        var expectedOrder = new DeliveryStatus[] {
            DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR, DeliveryStatus.PICKED_UP,
            DeliveryStatus.EN_ROUTE_TO_CUSTOMER, DeliveryStatus.ARRIVED_AT_CUSTOMER};

        for (var next : expectedOrder) {
            task.advance(task.status(), NOW.plusSeconds(60));
            assertThat(task.status()).isEqualTo(next);
            assertThat(task.reachedAt(next)).isEqualTo(NOW.plusSeconds(60));
        }
    }

    @Test
    void advancingFromAStaleStepIsAConflictAndChangesNothing() {
        var task = assignedTask(driver);
        task.advance(DeliveryStatus.ASSIGNED, NOW.plusSeconds(20));

        assertThatThrownBy(() -> task.advance(DeliveryStatus.ASSIGNED, NOW.plusSeconds(30)))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("DELIVERY_STATE_CONFLICT"));
        assertThat(task.status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_VENDOR);
    }

    @Test
    void advancingCannotCompleteTheDeliveryWithoutTheCode() {
        var task = arrivedAtCustomer(driver);

        assertThatThrownBy(() -> task.advance(DeliveryStatus.ARRIVED_AT_CUSTOMER, NOW.plusSeconds(300)))
            .isInstanceOf(ConflictException.class);
        assertThat(task.status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
    }

    @Test
    void theRightCodeDeliversTheTask() {
        var task = arrivedAtCustomer(driver);

        var result = task.complete(" " + CODE + " ", 5, NOW.plusSeconds(400));

        assertThat(result).isEqualTo(CompletionResult.DELIVERED);
        assertThat(task.status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(task.reachedAt(DeliveryStatus.DELIVERED)).isEqualTo(NOW.plusSeconds(400));
    }

    @Test
    void aWrongCodeCountsAFailureAndLeavesTheTaskOpen() {
        var task = arrivedAtCustomer(driver);

        var result = task.complete("0000", 5, NOW.plusSeconds(400));

        assertThat(result).isEqualTo(CompletionResult.WRONG_CODE);
        assertThat(task.status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
        assertThat(task.deliveryCodeFailures()).isEqualTo(1);
    }

    @Test
    void theTaskLocksAfterTheMaximumWrongCodesEvenForTheRightCode() {
        var task = arrivedAtCustomer(driver);

        for (var attempt = 1; attempt < 3; attempt++) {
            assertThat(task.complete("0000", 3, NOW.plusSeconds(400))).isEqualTo(CompletionResult.WRONG_CODE);
        }
        assertThat(task.complete("0000", 3, NOW.plusSeconds(400))).isEqualTo(CompletionResult.LOCKED);
        assertThat(task.complete(CODE, 3, NOW.plusSeconds(500))).isEqualTo(CompletionResult.LOCKED);
        assertThat(task.status()).isEqualTo(DeliveryStatus.ARRIVED_AT_CUSTOMER);
    }

    @ParameterizedTest
    @EnumSource(value = DeliveryStatus.class, names = {
        "ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR", "PICKED_UP", "EN_ROUTE_TO_CUSTOMER", "DELIVERED"})
    void completingIsOnlyPossibleAtTheCustomer(DeliveryStatus status) {
        var task = statusOf(status);

        assertThatThrownBy(() -> task.complete(CODE, 5, NOW.plusSeconds(500))).isInstanceOf(ConflictException.class);
    }

    @Test
    void anUnassignedOrFailedTaskCannotBeCompleted() {
        var failed = newTask();
        failed.failDispatch(NOW.plusSeconds(60));

        assertThatThrownBy(() -> newTask().complete(CODE, 5, NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> failed.complete(CODE, 5, NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void releasingBeforePickupReturnsTheTaskToTheQueueAndKeepsTheOffersCounted() {
        var task = newTask();
        task.recordOffer(NOW);
        task.assignTo(driver, NOW.plusSeconds(5));
        task.advance(DeliveryStatus.ASSIGNED, NOW.plusSeconds(10));

        task.release(NOW.plusSeconds(20));

        assertThat(task.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(task.driverId()).isNull();
        assertThat(task.offersMade()).isEqualTo(1);
        assertThat(task.reachedAt(DeliveryStatus.ASSIGNED)).isNull();
        assertThat(task.reachedAt(DeliveryStatus.EN_ROUTE_TO_VENDOR)).isNull();
    }

    @ParameterizedTest
    @EnumSource(value = DeliveryStatus.class, names = {"PICKED_UP", "EN_ROUTE_TO_CUSTOMER", "ARRIVED_AT_CUSTOMER", "DELIVERED"})
    void aTaskCannotBeReleasedAfterPickup(DeliveryStatus status) {
        var task = statusOf(status);

        assertThatThrownBy(() -> task.release(NOW.plusSeconds(500)))
            .isInstanceOfSatisfying(ConflictException.class, e -> assertThat(e.code()).isEqualTo("DELIVERY_NOT_RELEASABLE"));
        assertThat(task.status()).isEqualTo(status);
    }

    @Test
    void aTaskIsOfferedAtMostTheConfiguredNumberOfTimes() {
        var task = newTask();

        task.recordOffer(NOW);
        task.recordOffer(NOW);
        assertThat(task.canBeOffered(3)).isTrue();

        task.recordOffer(NOW);
        assertThat(task.canBeOffered(3)).isFalse();
    }

    @Test
    void recordingAnOfferOnATaskThatIsNotUnassignedIsAConflict() {
        var task = assignedTask(driver);

        assertThatThrownBy(() -> task.recordOffer(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void dispatchFailsOnlyFromUnassignedAndRedispatchResetsTheOfferCount() {
        var task = newTask();
        task.recordOffer(NOW);
        task.recordOffer(NOW);
        task.recordOffer(NOW);

        task.failDispatch(NOW.plusSeconds(60));
        assertThat(task.status()).isEqualTo(DeliveryStatus.DISPATCH_FAILED);
        assertThat(task.reachedAt(DeliveryStatus.DISPATCH_FAILED)).isEqualTo(NOW.plusSeconds(60));

        task.redispatch(NOW.plusSeconds(120));
        assertThat(task.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(task.offersMade()).isZero();
        assertThat(task.reachedAt(DeliveryStatus.DISPATCH_FAILED)).isNull();
        assertThat(task.canBeOffered(3)).isTrue();
    }

    @Test
    void anAdminCanAssignAFailedTaskToADriver() {
        var task = newTask();
        task.failDispatch(NOW.plusSeconds(60));

        task.assignManually(driver, NOW.plusSeconds(90));

        assertThat(task.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(task.driverId()).isEqualTo(driver);
        assertThat(task.reachedAt(DeliveryStatus.DISPATCH_FAILED)).isNull();
    }

    @Test
    void anAdminCanAlsoRedispatchOrAssignATaskThatIsStillWaitingForADriver() {
        var waiting = newTask();
        waiting.recordOffer(NOW);
        waiting.recordOffer(NOW);

        waiting.redispatch(NOW.plusSeconds(30));

        assertThat(waiting.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(waiting.offersMade()).isZero();

        var assigned = newTask();
        assigned.assignManually(driver, NOW.plusSeconds(30));
        assertThat(assigned.status()).isEqualTo(DeliveryStatus.ASSIGNED);
        assertThat(assigned.driverId()).isEqualTo(driver);
    }

    @Test
    void aTaskAlreadyWithARiderCannotBeAssignedManuallyOrRedispatched() {
        var onTheWay = assignedTask(driver);

        assertThatThrownBy(() -> onTheWay.assignManually(driver, NOW))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> {
                assertThat(conflict.code()).isEqualTo("DELIVERY_STATE_CONFLICT");
                assertThat(conflict.properties()).containsEntry("currentStatus", "ASSIGNED");
                assertThat(conflict.properties()).doesNotContainKey("status");
            });
        assertThatThrownBy(() -> onTheWay.redispatch(NOW)).isInstanceOf(ConflictException.class);
        assertThatThrownBy(() -> assignedTask(driver).failDispatch(NOW)).isInstanceOf(ConflictException.class);
    }

    @Test
    void aTaskHasWaitedLongerOnlyAfterTheLimitPasses() {
        var task = newTask();

        assertThat(task.hasWaitedLongerThan(Duration.ofMinutes(10), NOW.plus(Duration.ofMinutes(10)))).isFalse();
        assertThat(task.hasWaitedLongerThan(Duration.ofMinutes(10), NOW.plus(Duration.ofMinutes(10)).plusSeconds(1)))
            .isTrue();
    }

    @Test
    void everyDriverStepHasExactlyOneSuccessorAndTheEndStatesHaveNone() {
        var withSuccessor = EnumSet.of(
            DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
            DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER);

        for (var status : DeliveryStatus.values()) {
            assertThat(status.nextStep().isPresent()).isEqualTo(withSuccessor.contains(status));
        }
    }

    private DeliveryTask statusOf(DeliveryStatus status) {
        var task = assignedTask(driver);
        var step = NOW.plusSeconds(30);
        while (task.status() != status) {
            if (task.status() == DeliveryStatus.ARRIVED_AT_CUSTOMER) {
                task.complete(CODE, 5, step);
            } else {
                task.advance(task.status(), step);
            }
            step = step.plusSeconds(10);
        }
        return task;
    }

    @ParameterizedTest
    @EnumSource(value = DeliveryStatus.class, names = {"UNASSIGNED", "DISPATCH_FAILED"})
    void anUnassignedTaskCanBeCancelled(DeliveryStatus status) {
        var task = newTask();
        if (status == DeliveryStatus.DISPATCH_FAILED) {
            task.failDispatch(NOW.plusSeconds(60));
        }

        task.cancel(NOW.plusSeconds(120));

        assertThat(task.status()).isEqualTo(DeliveryStatus.CANCELLED);
        assertThat(task.reachedAt(DeliveryStatus.CANCELLED)).isEqualTo(NOW.plusSeconds(120));
    }

    @Test
    void cancellingAnAssignedTaskFreesTheDriver() {
        var task = assignedTask(driver);

        task.cancel(NOW.plusSeconds(120));

        assertThat(task.status()).isEqualTo(DeliveryStatus.CANCELLED);
        assertThat(task.driverId()).isNull();
    }

    @Test
    void aTaskThatWasPickedUpCanNoLongerBeCancelled() {
        var task = assignedTask(driver);
        task.advance(DeliveryStatus.ASSIGNED, NOW.plusSeconds(10));
        task.advance(DeliveryStatus.EN_ROUTE_TO_VENDOR, NOW.plusSeconds(20));
        task.advance(DeliveryStatus.ARRIVED_AT_VENDOR, NOW.plusSeconds(30));

        assertThatThrownBy(() -> task.cancel(NOW.plusSeconds(50)))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> assertThat(conflict.code()).isEqualTo("ORDER_ALREADY_PICKED_UP"));
        assertThat(task.status()).isEqualTo(DeliveryStatus.PICKED_UP);
        assertThat(task.driverId()).isEqualTo(driver);
    }

    @Test
    void cancellingAnAlreadyCancelledTaskChangesNothing() {
        var task = newTask();
        task.cancel(NOW.plusSeconds(10));

        task.cancel(NOW.plusSeconds(99));

        assertThat(task.reachedAt(DeliveryStatus.CANCELLED)).isEqualTo(NOW.plusSeconds(10));
    }

    @Test
    void theDropoffDetailsCanBeChangedBeforePickupWithoutMovingThePin() {
        var task = assignedTask(driver);
        var pin = task.dropoff().point();

        task.changeDropoffDetails(
            new DropoffPoint(pin, "red gate", "Rue 12", null, null, "Floor 2", "Ring twice", "Awa", "+22370000001"),
            NOW.plusSeconds(30));

        assertThat(task.dropoff().landmark()).isEqualTo("red gate");
        assertThat(task.dropoff().buildingDetails()).isEqualTo("Floor 2");
        assertThat(task.dropoff().point()).isEqualTo(pin);
        assertThat(task.updatedAt()).isEqualTo(NOW.plusSeconds(30));
    }

    @Test
    void theDropoffDetailsCanNoLongerBeChangedOnceTheOrderIsPickedUp() {
        var task = arrivedAtCustomer(driver);

        assertThatThrownBy(() -> task.changeDropoffDetails(task.dropoff(), NOW.plusSeconds(500)))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> assertThat(conflict.code()).isEqualTo("ORDER_ALREADY_PICKED_UP"));
    }

    @Test
    void aNewTaskHasNoUnpersistedStatusChange() {
        assertThat(newTask().hasUnpersistedStatusChange()).isFalse();
    }

    @Test
    void aStatusMoveIsUnpersistedUntilTheTaskIsMarkedPersisted() {
        var task = newTask();

        task.assignTo(UUID.randomUUID(), NOW.plusSeconds(10));

        assertThat(task.hasUnpersistedStatusChange()).isTrue();
        task.markPersisted();
        assertThat(task.hasUnpersistedStatusChange()).isFalse();
    }

    @Test
    void releasingAnAssignedTaskIsAStatusChange() {
        var task = newTask();
        task.assignTo(UUID.randomUUID(), NOW.plusSeconds(10));
        task.markPersisted();

        task.release(NOW.plusSeconds(20));

        assertThat(task.status()).isEqualTo(DeliveryStatus.UNASSIGNED);
        assertThat(task.hasUnpersistedStatusChange()).isTrue();
    }

    private DeliveryTask enRouteToCustomer() {
        var task = assignedTask(driver);
        while (task.status() != DeliveryStatus.EN_ROUTE_TO_CUSTOMER) {
            task.advance(task.status(), NOW.plusSeconds(60));
        }
        return task;
    }

    @Test
    void theRightCodeWithProofArrivesAndDeliversInOneStep() {
        var task = enRouteToCustomer();

        assertThat(task.completeWithProof(CODE, 3, NOW.plusSeconds(400))).isEqualTo(CompletionResult.DELIVERED);

        assertThat(task.status()).isEqualTo(DeliveryStatus.DELIVERED);
        assertThat(task.reachedAt(DeliveryStatus.ARRIVED_AT_CUSTOMER)).isEqualTo(NOW.plusSeconds(400));
        assertThat(task.reachedAt(DeliveryStatus.DELIVERED)).isEqualTo(NOW.plusSeconds(400));
    }

    @Test
    void wrongCodesWithProofCountTowardsTheSameLimitAsAfterArriving() {
        var task = enRouteToCustomer();
        task.completeWithProof("0000", 3, NOW.plusSeconds(400));
        task.completeWithProof("0000", 3, NOW.plusSeconds(401));
        task.advance(DeliveryStatus.EN_ROUTE_TO_CUSTOMER, NOW.plusSeconds(402));

        assertThat(task.complete("0000", 3, NOW.plusSeconds(403))).isEqualTo(CompletionResult.LOCKED);
        assertThat(task.isCodeLocked(3)).isTrue();
    }

    @Test
    void aDeliveryLockedOnTheWayCanBeUnlockedOrCompletedByAnAdmin() {
        var unlocked = enRouteToCustomer();
        var completed = enRouteToCustomer();
        for (var attempt = 0; attempt < 3; attempt++) {
            unlocked.completeWithProof("0000", 3, NOW.plusSeconds(400));
            completed.completeWithProof("0000", 3, NOW.plusSeconds(400));
        }
        assertThat(unlocked.completeWithProof(CODE, 3, NOW.plusSeconds(401))).isEqualTo(CompletionResult.LOCKED);

        unlocked.unlockDeliveryCode(3, NOW.plusSeconds(500));
        completed.completeWithoutCode(3, NOW.plusSeconds(500));

        assertThat(unlocked.completeWithProof(CODE, 3, NOW.plusSeconds(501))).isEqualTo(CompletionResult.DELIVERED);
        assertThat(completed.status()).isEqualTo(DeliveryStatus.DELIVERED);
    }

    @Test
    void anAdminCannotCompleteADeliveryOnTheWayThatIsNotLocked() {
        var task = enRouteToCustomer();

        assertThatThrownBy(() -> task.completeWithoutCode(3, NOW.plusSeconds(400))).isInstanceOf(ConflictException.class);
        assertThat(task.status()).isEqualTo(DeliveryStatus.EN_ROUTE_TO_CUSTOMER);
    }

    @ParameterizedTest
    @EnumSource(value = DeliveryStatus.class, names = {
        "ASSIGNED", "EN_ROUTE_TO_VENDOR", "ARRIVED_AT_VENDOR", "PICKED_UP", "ARRIVED_AT_CUSTOMER", "DELIVERED"})
    void completingWithProofIsOnlyPossibleOnTheWayToTheCustomer(DeliveryStatus status) {
        var task = statusOf(status);

        assertThatThrownBy(() -> task.completeWithProof(CODE, 3, NOW.plusSeconds(400)))
            .isInstanceOf(ConflictException.class);
    }
}
