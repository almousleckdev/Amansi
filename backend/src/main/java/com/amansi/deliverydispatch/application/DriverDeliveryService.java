package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
import com.amansi.deliverydispatch.domain.DeliveryPartyDirectory;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

@Service
public class DriverDeliveryService {

    private static final int MAX_RELEASE_REASON_LENGTH = 200;

    private final DeliveryTaskRepository tasks;
    private final DeliveryOfferRepository offers;
    private final DeliveryAssignmentRepository assignments;
    private final DriverLocationStore locations;
    private final DriverAvailabilityService availability;
    private final DispatchService dispatch;
    private final TravelEstimator estimator;
    private final DispatchPolicy policy;
    private final Clock clock;
    private final DeliveryTaskWriter writer;
    private final ApplicationEventPublisher events;
    private final DeliveryCompletionRecorder completion;
    private final ArrivalGeofence geofence;
    private final DeliveryPartyDirectory parties;

    public DriverDeliveryService(
            DeliveryTaskRepository tasks, DeliveryOfferRepository offers, DeliveryAssignmentRepository assignments,
            DriverLocationStore locations, DriverAvailabilityService availability,
            DispatchService dispatch, TravelEstimator estimator, DispatchPolicy policy, Clock clock,
            ApplicationEventPublisher events, DeliveryCompletionRecorder completion,
            ArrivalGeofence geofence, DeliveryPartyDirectory parties, DeliveryTaskWriter writer) {
        this.tasks = tasks;
        this.offers = offers;
        this.assignments = assignments;
        this.locations = locations;
        this.availability = availability;
        this.dispatch = dispatch;
        this.estimator = estimator;
        this.policy = policy;
        this.clock = clock;
        this.events = events;
        this.completion = completion;
        this.geofence = geofence;
        this.parties = parties;
        this.writer = writer;
    }

    @Transactional(readOnly = true)
    public Optional<DriverOfferView> currentOffer(UUID driverId) {
        return offers.findPendingByDriver(driverId, clock.instant()).map(offer -> {
            var task = tasks.findById(offer.deliveryTaskId()).orElseThrow();
            return new DriverOfferView(
                offer, task, estimator.legOf(offer.pickupDistanceMeters()),
                estimator.legOf(task.deliveryDistanceMeters()));
        });
    }

    @Transactional(readOnly = true)
    public Optional<DriverDeliveryView> currentDelivery(UUID driverId) {
        return tasks.findInProgressByDriver(driverId).map(this::viewFor);
    }

    @Transactional(readOnly = true)
    public DriverDeliveryView delivery(UUID driverId, UUID taskId) {
        return viewFor(ownTask(driverId, tasks.findById(taskId)));
    }

    @Transactional
    public DriverDeliveryView advance(UUID driverId, UUID taskId, DeliveryStatus expected) {
        var task = ownTask(driverId, tasks.findByIdForUpdate(taskId));
        if (task.status() == expected) {
            requireArrivalLocation(driverId, task, expected);
        }
        var before = task.status();
        task.advance(expected, clock.instant());
        writer.save(task);
        if (task.status() != before) {
            milestoneOf(task.status()).ifPresent(milestone -> events.publishEvent(
                new DeliveryMilestoneReached(task.customerId(), task.orderId(), task.orderReference(), milestone)));
        }
        return viewFor(task);
    }

    private static Optional<DeliveryMilestone> milestoneOf(DeliveryStatus status) {
        return switch (status) {
            case ARRIVED_AT_VENDOR -> Optional.of(DeliveryMilestone.ARRIVED_AT_RESTAURANT);
            case PICKED_UP -> Optional.of(DeliveryMilestone.PICKED_UP);
            case ARRIVED_AT_CUSTOMER -> Optional.of(DeliveryMilestone.ARRIVED_AT_CUSTOMER);
            default -> Optional.empty();
        };
    }

    @Transactional
    public CompletionResult complete(UUID driverId, UUID taskId, String code) {
        var task = ownTask(driverId, tasks.findByIdForUpdate(taskId));
        var now = clock.instant();
        var failuresBefore = task.deliveryCodeFailures();
        var result = task.complete(code, policy.maxCodeFailures(), now);
        writer.save(task);
        if (result == CompletionResult.LOCKED && failuresBefore < policy.maxCodeFailures()) {
            events.publishEvent(lockedEventOf(task, driverId, now));
        }
        if (result == CompletionResult.DELIVERED) {
            completion.recordDelivered(task, now);
        }
        return result;
    }

    @Transactional
    public void release(UUID driverId, UUID taskId, String reason) {
        var normalized = reason.trim();
        if (normalized.isEmpty() || normalized.length() > MAX_RELEASE_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_RELEASE_REASON_LENGTH + " characters");
        }
        var task = ownTask(driverId, tasks.findByIdForUpdate(taskId));
        var now = clock.instant();
        task.release(now);
        writer.save(task);
        assignments.close(task.id(), AssignmentOutcome.RELEASED, normalized, now);
        availability.release(driverId);
        dispatch.offerTo(task);
    }

    @Transactional(readOnly = true)
    public Page<DriverHistoryView> history(UUID driverId, Set<AssignmentOutcome> outcomes, PageRequest pageRequest) {
        return assignments.historyOf(driverId, outcomes, pageRequest)
            .map(entry -> new DriverHistoryView(entry, estimator.legOf(entry.task().deliveryDistanceMeters())));
    }

    private void requireArrivalLocation(UUID driverId, DeliveryTask task, DeliveryStatus expected) {
        switch (expected) {
            case EN_ROUTE_TO_VENDOR -> geofence.requireAtPickup(driverId, task);
            case EN_ROUTE_TO_CUSTOMER -> geofence.requireAtDropoff(driverId, task);
            default -> {
            }
        }
    }

    @Transactional
    public void removeFromHistory(UUID driverId, UUID taskId) {
        if (assignments.removeFromHistory(taskId, driverId, clock.instant()) > 0) {
            return;
        }
        if (assignments.hasOpenAssignment(taskId, driverId)) {
            throw new ConflictException(
                "a delivery in progress cannot be removed", "DELIVERY_NOT_REMOVABLE", Map.of());
        }
        throw new ResourceNotFoundException("delivery not found");
    }

    private DeliveryCodeLocked lockedEventOf(DeliveryTask task, UUID driverId, Instant now) {
        var dropoff = task.dropoff();
        var dropoffAddress = Stream.of(dropoff.landmark(), dropoff.street(), dropoff.neighborhood(), dropoff.city())
            .filter(part -> part != null && !part.isBlank())
            .collect(Collectors.joining(", "));
        return new DeliveryCodeLocked(
            task.id(), task.orderId(), task.orderReference(), task.businessId(), task.pickup().name(),
            task.pickup().address(), task.pickup().phoneNumber(), task.customerId(), dropoff.recipientName(),
            dropoff.recipientPhone(), dropoffAddress, driverId, task.deliveryCodeFailures(), now);
    }

    private DriverDeliveryView viewFor(DeliveryTask task) {
        var driverId = task.driverId();
        var position = driverId == null ? Optional.<DriverPosition>empty()
            : locations.positionOf(driverId);
        var target = task.status().hasBeenPickedUp()
            ? task.dropoff().point()
            : task.pickup().point();
        var route = position.flatMap(p -> estimator.routeBetween(p.point(), target)).orElse(null);
        var remaining = route != null
            ? estimator.legAlong(route)
            : position.map(p -> estimator.legBetween(p.point(), target)).orElse(null);
        return new DriverDeliveryView(task, remaining, estimator.legOf(task.deliveryDistanceMeters()), route,
            parties.picturesOf(task.businessId(), task.customerId()));
    }

    private DeliveryTask ownTask(UUID driverId, Optional<DeliveryTask> found) {
        return found
            .filter(task -> task.isAssignedTo(driverId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
    }

}
