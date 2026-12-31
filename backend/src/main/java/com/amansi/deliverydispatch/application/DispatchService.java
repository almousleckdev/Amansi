package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.OrderReadyForPickup;
import com.amansi.cartordering.application.DropoffDetailsChange;
import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveryCode;
import com.amansi.deliverydispatch.domain.DeliveryOffer;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DropoffPoint;
import com.amansi.deliverydispatch.domain.NearbyDriver;
import com.amansi.deliverydispatch.domain.PickupPoint;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.random.RandomGenerator;

@Service
public class DispatchService {

    private static final int CANDIDATE_LIMIT = 20;
    private static final String ORDER_CANCELLED_REASON = "ORDER_CANCELLED";

    private final DeliveryTaskRepository tasks;
    private final DeliveryOfferRepository offers;
    private final DeliveryAssignmentRepository assignments;
    private final DriverLocationStore locations;
    private final DriverAvailabilityService availability;
    private final DispatchPolicy policy;
    private final Clock clock;
    private final DeliveryTaskWriter writer;
    private final ApplicationEventPublisher events;
    private final RandomGenerator random = new SecureRandom();

    public DispatchService(
            DeliveryTaskRepository tasks, DeliveryOfferRepository offers, DeliveryAssignmentRepository assignments,
            DriverLocationStore locations, DriverAvailabilityService availability, DispatchPolicy policy,
            Clock clock, ApplicationEventPublisher events, DeliveryTaskWriter writer) {
        this.tasks = tasks;
        this.offers = offers;
        this.assignments = assignments;
        this.locations = locations;
        this.availability = availability;
        this.policy = policy;
        this.clock = clock;
        this.events = events;
        this.writer = writer;
    }

    @Transactional
    public void createTaskFor(OrderReadyForPickup order) {
        var pickup = new PickupPoint(
            order.pickupName(), order.pickupAddress(), order.pickupPhoneNumber(),
            GeoPoint.of(order.pickupLatitude(), order.pickupLongitude()));
        var dropoff = new DropoffPoint(
            GeoPoint.of(order.dropoffLatitude(), order.dropoffLongitude()), order.dropoffLandmark(),
            order.dropoffStreet(), order.dropoffNeighborhood(), order.dropoffCity(), order.dropoffBuildingDetails(),
            order.dropoffNote(), order.recipientName(), order.recipientPhone());
        var task = DeliveryTask.create(
            order.orderId(), order.businessId(), order.customerId(), order.reference(),
            DeliveryCode.generate(random), pickup, dropoff, order.itemCount(), order.deliveryDistanceMeters(),
            order.deliveryFee(), order.driverFee(), clock.instant());
        if (tasks.insertIfAbsent(task)) {
            offerTo(task);
        }
    }

    @Transactional
    public void withdrawDeliveryOf(UUID orderId) {
        tasks.findByOrderId(orderId).ifPresent(found -> {
            var task = tasks.findByIdForUpdate(found.id()).orElseThrow();
            var driverId = task.driverId();
            var now = clock.instant();
            task.cancel(now);
            writer.save(task);
            offers.withdrawAll(task.id(), now);
            if (driverId != null) {
                assignments.close(task.id(), AssignmentOutcome.RELEASED, ORDER_CANCELLED_REASON, now);
                availability.release(driverId);
                events.publishEvent(new DeliveryCancelled(driverId, task.orderReference()));
            }
        });
    }

    @Transactional
    public void changeDropoffDetailsOf(UUID orderId, DropoffDetailsChange details) {
        tasks.findByOrderId(orderId).ifPresent(found -> {
            var task = tasks.findByIdForUpdate(found.id()).orElseThrow();
            var current = task.dropoff();
            task.changeDropoffDetails(
                new DropoffPoint(
                    current.point(), details.landmark(), details.street(), details.neighborhood(), details.city(),
                    details.buildingDetails(), details.note(), details.recipientName(), details.recipientPhone()),
                clock.instant());
            writer.save(task);
        });
    }

    @Transactional
    public int expireOffers() {
        return offers.expireDue(clock.instant());
    }

    @Transactional
    public void dispatch(UUID taskId) {
        tasks.findByIdForUpdate(taskId)
            .filter(task -> task.status() == DeliveryStatus.UNASSIGNED)
            .ifPresent(this::offerTo);
    }

    @Transactional
    public DeliveryTask acceptOffer(UUID driverId, UUID offerId) {
        var now = clock.instant();
        var offer = ownOffer(driverId, offerId);
        var task = tasks.findByIdForUpdate(offer.deliveryTaskId())
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        if (offer.isAccepted() && task.isAssignedTo(driverId)) {
            return task;
        }
        offer.accept(now);
        if (task.status() != DeliveryStatus.UNASSIGNED) {
            throw new ConflictException(
                "this delivery request is no longer available", DeliveryOffer.UNAVAILABLE_CODE, Map.of());
        }
        availability.claim(driverId);
        task.assignTo(driverId, now);
        writer.save(task);
        offers.save(offer);
        offers.withdrawOthers(task.id(), offer.id(), now);
        assignments.open(task.id(), driverId, now);
        events.publishEvent(new DeliveryMilestoneReached(
            task.customerId(), task.orderId(), task.orderReference(), DeliveryMilestone.RIDER_ASSIGNED));
        return task;
    }

    @Transactional
    public void declineOffer(UUID driverId, UUID offerId) {
        var offer = ownOffer(driverId, offerId);
        var task = tasks.findByIdForUpdate(offer.deliveryTaskId())
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        offer.decline(clock.instant());
        offers.save(offer);
        offerTo(task);
    }

    void offerTo(DeliveryTask task) {
        var now = clock.instant();
        if (offers.hasPendingFor(task.id())) {
            return;
        }
        if (!task.canBeOffered(policy.maxOffers())) {
            failDispatch(task);
            return;
        }
        nextCandidate(task).ifPresentOrElse(candidate -> {
            var offer = DeliveryOffer.make(
                task.id(), candidate.driverId(), candidate.distanceMeters(), now, policy.offerLifetime());
            offers.insert(offer);
            events.publishEvent(new DeliveryOfferMade(
                offer.id(), offer.driverId(), task.pickup().name(), offer.pickupDistanceMeters(), offer.expiresAt()));
            task.recordOffer(now);
            writer.save(task);
        }, () -> {
            if (task.hasWaitedLongerThan(policy.noDriverTimeout(), now)) {
                failDispatch(task);
            }
        });
    }

    private void failDispatch(DeliveryTask task) {
        task.failDispatch(clock.instant());
        writer.save(task);
        events.publishEvent(new DispatchFailed(
            task.id(), task.orderId(), task.orderReference(), task.businessId(), task.pickup().name()));
    }

    private Optional<NearbyDriver> nextCandidate(DeliveryTask task) {
        var now = clock.instant();
        var alreadyOffered = offers.driversOfferedTo(task.id());
        var nearby = locations.nearest(task.pickup().point(), policy.radiusMeters(), CANDIDATE_LIMIT).stream()
            .filter(driver -> !alreadyOffered.contains(driver.driverId()))
            .toList();
        var ids = nearby.stream().map(NearbyDriver::driverId).toList();
        var available = availability.availableAmong(ids);
        var busy = offers.driversHoldingAnOfferAmong(ids, now);
        return nearby.stream()
            .filter(driver -> available.contains(driver.driverId()) && !busy.contains(driver.driverId()))
            .findFirst();
    }

    private DeliveryOffer ownOffer(UUID driverId, UUID offerId) {
        return offers.findByIdForUpdate(offerId)
            .filter(offer -> offer.driverId().equals(driverId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery request not found"));
    }


    List<UUID> unassignedTaskIds() {
        return tasks.findUnassignedIds();
    }
}
