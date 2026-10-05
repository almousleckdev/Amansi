package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.OrderDeliveryService;
import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.CompletionResult;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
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
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Service
public class DriverDeliveryService {

    private static final int MAX_RELEASE_REASON_LENGTH = 200;

    private final DeliveryTaskRepository tasks;
    private final DeliveryOfferRepository offers;
    private final DeliveryAssignmentRepository assignments;
    private final DriverLocationStore locations;
    private final DriverAvailabilityService availability;
    private final OrderDeliveryService orders;
    private final DispatchService dispatch;
    private final TravelEstimator estimator;
    private final DispatchPolicy policy;
    private final Clock clock;
    private final ApplicationEventPublisher events;

    public DriverDeliveryService(
            DeliveryTaskRepository tasks, DeliveryOfferRepository offers, DeliveryAssignmentRepository assignments,
            DriverLocationStore locations, DriverAvailabilityService availability, OrderDeliveryService orders,
            DispatchService dispatch, TravelEstimator estimator, DispatchPolicy policy, Clock clock,
            ApplicationEventPublisher events) {
        this.tasks = tasks;
        this.offers = offers;
        this.assignments = assignments;
        this.locations = locations;
        this.availability = availability;
        this.orders = orders;
        this.dispatch = dispatch;
        this.estimator = estimator;
        this.policy = policy;
        this.clock = clock;
        this.events = events;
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
        task.advance(expected, clock.instant());
        save(task);
        return viewFor(task);
    }

    @Transactional
    public CompletionResult complete(UUID driverId, UUID taskId, String code) {
        var task = ownTask(driverId, tasks.findByIdForUpdate(taskId));
        var now = clock.instant();
        var result = task.complete(code, policy.maxCodeFailures(), now);
        save(task);
        if (result == CompletionResult.DELIVERED) {
            assignments.close(task.id(), AssignmentOutcome.DELIVERED, null, now);
            availability.release(driverId);
            orders.markDelivered(task.orderId());
            events.publishEvent(new DeliveryCompleted(task.id(), driverId, task.orderReference(), task.driverEarning(), now));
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
        save(task);
        assignments.close(task.id(), AssignmentOutcome.RELEASED, normalized, now);
        availability.release(driverId);
        dispatch.offerTo(task);
    }

    @Transactional(readOnly = true)
    public Page<DriverHistoryView> history(UUID driverId, Set<AssignmentOutcome> outcomes, PageRequest pageRequest) {
        return assignments.historyOf(driverId, outcomes, pageRequest)
            .map(entry -> new DriverHistoryView(entry, estimator.legOf(entry.task().deliveryDistanceMeters())));
    }

    private DriverDeliveryView viewFor(DeliveryTask task) {
        var driverId = task.driverId();
        var position = driverId == null ? Optional.<DriverPosition>empty()
            : locations.positionOf(driverId);
        var target = task.status().hasBeenPickedUp()
            ? task.dropoff().point()
            : task.pickup().point();
        var remaining = position.map(p -> estimator.legBetween(p.point(), target)).orElse(null);
        return new DriverDeliveryView(task, remaining, estimator.legOf(task.deliveryDistanceMeters()));
    }

    private DeliveryTask ownTask(UUID driverId, Optional<DeliveryTask> found) {
        return found
            .filter(task -> task.isAssignedTo(driverId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
    }

    private void save(DeliveryTask task) {
        if (!tasks.save(task)) {
            throw new ConflictException("the delivery changed while it was being updated, please refresh");
        }
    }
}
