package com.amansi.deliverydispatch.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.EnumMap;
import java.util.Map;
import java.util.UUID;

public class DeliveryTask {

    private final UUID id;
    private final UUID orderId;
    private final UUID businessId;
    private final UUID customerId;
    private final String orderReference;
    private DeliveryStatus status;
    private DeliveryStatus persistedStatus;
    private @Nullable UUID driverId;
    private final String deliveryCode;
    private int deliveryCodeFailures;
    private int offersMade;
    private final PickupPoint pickup;
    private DropoffPoint dropoff;
    private final int itemCount;
    private final long deliveryDistanceMeters;
    private final Money deliveryFee;
    private final Money driverEarning;
    private final Instant createdAt;
    private final Map<DeliveryStatus, Instant> reachedAt;
    private Instant updatedAt;
    private long version;

    private DeliveryTask(
            UUID id, UUID orderId, UUID businessId, UUID customerId, String orderReference, DeliveryStatus status,
            @Nullable UUID driverId, String deliveryCode, int deliveryCodeFailures, int offersMade,
            PickupPoint pickup, DropoffPoint dropoff, int itemCount, long deliveryDistanceMeters,
            Money deliveryFee, Money driverEarning, Instant createdAt, Map<DeliveryStatus, Instant> reachedAt,
            Instant updatedAt, long version) {
        this.id = id;
        this.orderId = orderId;
        this.businessId = businessId;
        this.customerId = customerId;
        this.orderReference = orderReference;
        this.status = status;
        this.persistedStatus = status;
        this.driverId = driverId;
        this.deliveryCode = deliveryCode;
        this.deliveryCodeFailures = deliveryCodeFailures;
        this.offersMade = offersMade;
        this.pickup = pickup;
        this.dropoff = dropoff;
        this.itemCount = itemCount;
        this.deliveryDistanceMeters = deliveryDistanceMeters;
        this.deliveryFee = deliveryFee;
        this.driverEarning = driverEarning;
        this.createdAt = createdAt;
        this.reachedAt = new EnumMap<>(DeliveryStatus.class);
        this.reachedAt.putAll(reachedAt);
        this.updatedAt = updatedAt;
        this.version = version;
    }

    public static DeliveryTask create(
            UUID orderId, UUID businessId, UUID customerId, String orderReference, String deliveryCode,
            PickupPoint pickup, DropoffPoint dropoff, int itemCount, long deliveryDistanceMeters,
            Money deliveryFee, Money driverFee, Instant now) {
        var earning = deliveryFee.amountMinorUnits() > driverFee.amountMinorUnits()
            ? deliveryFee.subtract(driverFee)
            : Money.zero(deliveryFee.currency());
        return new DeliveryTask(
            UUID.randomUUID(), orderId, businessId, customerId, orderReference, DeliveryStatus.UNASSIGNED, null,
            deliveryCode, 0, 0, pickup, dropoff, itemCount, deliveryDistanceMeters, deliveryFee, earning, now,
            Map.of(), now, 0);
    }

    public static DeliveryTask reconstitute(
            UUID id, UUID orderId, UUID businessId, UUID customerId, String orderReference, DeliveryStatus status,
            @Nullable UUID driverId, String deliveryCode, int deliveryCodeFailures, int offersMade,
            PickupPoint pickup, DropoffPoint dropoff, int itemCount, long deliveryDistanceMeters,
            Money deliveryFee, Money driverEarning, Instant createdAt, Map<DeliveryStatus, Instant> reachedAt,
            Instant updatedAt, long version) {
        return new DeliveryTask(
            id, orderId, businessId, customerId, orderReference, status, driverId, deliveryCode,
            deliveryCodeFailures, offersMade, pickup, dropoff, itemCount, deliveryDistanceMeters, deliveryFee,
            driverEarning, createdAt, reachedAt, updatedAt, version);
    }

    public boolean canBeOffered(int maxOffers) {
        return status == DeliveryStatus.UNASSIGNED && offersMade < maxOffers;
    }

    public void recordOffer(Instant now) {
        requireStatus(DeliveryStatus.UNASSIGNED, "offered");
        offersMade++;
        updatedAt = now;
    }

    public void assignTo(UUID driver, Instant now) {
        requireStatus(DeliveryStatus.UNASSIGNED, "assigned");
        moveTo(DeliveryStatus.ASSIGNED, now);
        driverId = driver;
    }

    public void assignManually(UUID driver, Instant now) {
        requireWaitingForDriver("assigned manually");
        reachedAt.clear();
        moveTo(DeliveryStatus.ASSIGNED, now);
        driverId = driver;
    }

    public void advance(DeliveryStatus expected, Instant now) {
        if (status != expected) {
            throw new ConflictException(
                "the delivery is no longer at this step", "DELIVERY_STATE_CONFLICT",
                Map.of("currentStatus", status.name()));
        }
        var next = status.nextStep().orElseThrow(() -> new ConflictException(
            "this step cannot be advanced", "DELIVERY_STATE_CONFLICT", Map.of("currentStatus", status.name())));
        moveTo(next, now);
    }

    public boolean hasJustPassed(DeliveryStatus step) {
        return step.nextStep().filter(next -> next == status).isPresent();
    }

    public boolean isDelivered() {
        return status == DeliveryStatus.DELIVERED;
    }

    public CompletionResult complete(String providedCode, int maxFailures, Instant now) {
        requireStatus(DeliveryStatus.ARRIVED_AT_CUSTOMER, "completed");
        return enterCode(providedCode, maxFailures, now);
    }

    public CompletionResult completeWithProof(String providedCode, int maxFailures, Instant now) {
        requireStatus(DeliveryStatus.EN_ROUTE_TO_CUSTOMER, "completed with proof");
        return enterCode(providedCode, maxFailures, now);
    }

    private CompletionResult enterCode(String providedCode, int maxFailures, Instant now) {
        if (deliveryCodeFailures >= maxFailures) {
            return CompletionResult.LOCKED;
        }
        if (!DeliveryCode.matches(deliveryCode, providedCode)) {
            deliveryCodeFailures++;
            updatedAt = now;
            return deliveryCodeFailures >= maxFailures ? CompletionResult.LOCKED : CompletionResult.WRONG_CODE;
        }
        deliver(now);
        return CompletionResult.DELIVERED;
    }

    private void deliver(Instant now) {
        reachedAt.putIfAbsent(DeliveryStatus.ARRIVED_AT_CUSTOMER, now);
        moveTo(DeliveryStatus.DELIVERED, now);
    }

    public boolean isCodeLocked(int maxFailures) {
        return status.acceptsDeliveryCode() && deliveryCodeFailures >= maxFailures;
    }

    public void unlockDeliveryCode(int maxFailures, Instant now) {
        if (!isCodeLocked(maxFailures)) {
            throw new ConflictException(
                "the delivery code is not locked", "DELIVERY_CODE_NOT_LOCKED", Map.of("currentStatus", status.name()));
        }
        deliveryCodeFailures = 0;
        updatedAt = now;
    }

    public void completeWithoutCode(int maxFailures, Instant now) {
        if (!isCodeLocked(maxFailures)) {
            requireStatus(DeliveryStatus.ARRIVED_AT_CUSTOMER, "completed");
        }
        deliver(now);
    }

    public void release(Instant now) {
        if (!status.isReleasable()) {
            throw new ConflictException(
                "the delivery can no longer be given up", "DELIVERY_NOT_RELEASABLE", Map.of("currentStatus", status.name()));
        }
        reachedAt.clear();
        status = DeliveryStatus.UNASSIGNED;
        driverId = null;
        updatedAt = now;
    }

    public void cancel(Instant now) {
        if (status == DeliveryStatus.CANCELLED) {
            return;
        }
        if (!status.isCancellable()) {
            throw new ConflictException(
                "the order has already been picked up and can no longer be cancelled", "ORDER_ALREADY_PICKED_UP",
                Map.of("currentStatus", status.name()));
        }
        driverId = null;
        moveTo(DeliveryStatus.CANCELLED, now);
    }

    public void changeDropoffDetails(DropoffPoint updated, Instant now) {
        if (status.hasBeenPickedUp() || status == DeliveryStatus.CANCELLED) {
            throw new ConflictException(
                "the order has already been picked up and its delivery details can no longer be changed",
                "ORDER_ALREADY_PICKED_UP", Map.of("currentStatus", status.name()));
        }
        dropoff = new DropoffPoint(
            dropoff.point(), updated.landmark(), updated.street(), updated.neighborhood(), updated.city(),
            updated.buildingDetails(), updated.note(), updated.recipientName(), updated.recipientPhone());
        updatedAt = now;
    }

    public void failDispatch(Instant now) {
        requireStatus(DeliveryStatus.UNASSIGNED, "marked as failed");
        moveTo(DeliveryStatus.DISPATCH_FAILED, now);
    }

    public void redispatch(Instant now) {
        requireWaitingForDriver("dispatched again");
        reachedAt.remove(DeliveryStatus.DISPATCH_FAILED);
        status = DeliveryStatus.UNASSIGNED;
        offersMade = 0;
        updatedAt = now;
    }

    public void markPersisted() {
        version++;
        persistedStatus = status;
    }

    public boolean hasUnpersistedStatusChange() {
        return status != persistedStatus;
    }

    public boolean isAssignedTo(UUID driver) {
        return driver.equals(driverId);
    }

    public boolean hasWaitedLongerThan(Duration limit, Instant now) {
        return createdAt.plus(limit).isBefore(now);
    }

    private void moveTo(DeliveryStatus next, Instant now) {
        status = next;
        reachedAt.put(next, now);
        updatedAt = now;
    }

    private void requireWaitingForDriver(String action) {
        if (status != DeliveryStatus.UNASSIGNED && status != DeliveryStatus.DISPATCH_FAILED) {
            throw new ConflictException(
                "this delivery cannot be " + action + " from its current status", "DELIVERY_STATE_CONFLICT",
                Map.of("currentStatus", status.name()));
        }
    }

    private void requireStatus(DeliveryStatus expected, String action) {
        if (status != expected) {
            throw new ConflictException(
                "this delivery cannot be " + action + " from its current status", "DELIVERY_STATE_CONFLICT",
                Map.of("currentStatus", status.name()));
        }
    }

    public UUID id() {
        return id;
    }

    public UUID orderId() {
        return orderId;
    }

    public UUID businessId() {
        return businessId;
    }

    public UUID customerId() {
        return customerId;
    }

    public String orderReference() {
        return orderReference;
    }

    public DeliveryStatus status() {
        return status;
    }

    public @Nullable UUID driverId() {
        return driverId;
    }

    public String deliveryCode() {
        return deliveryCode;
    }

    public int deliveryCodeFailures() {
        return deliveryCodeFailures;
    }

    public int offersMade() {
        return offersMade;
    }

    public PickupPoint pickup() {
        return pickup;
    }

    public DropoffPoint dropoff() {
        return dropoff;
    }

    public int itemCount() {
        return itemCount;
    }

    public long deliveryDistanceMeters() {
        return deliveryDistanceMeters;
    }

    public Money deliveryFee() {
        return deliveryFee;
    }

    public Money driverEarning() {
        return driverEarning;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public @Nullable Instant reachedAt(DeliveryStatus status) {
        return reachedAt.get(status);
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    public long version() {
        return version;
    }
}
