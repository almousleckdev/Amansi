package com.amansi.deliverydispatch.domain;

import java.util.EnumSet;
import java.util.Optional;
import java.util.Set;

public enum DeliveryStatus {
    UNASSIGNED,
    ASSIGNED,
    EN_ROUTE_TO_VENDOR,
    ARRIVED_AT_VENDOR,
    PICKED_UP,
    EN_ROUTE_TO_CUSTOMER,
    ARRIVED_AT_CUSTOMER,
    DELIVERED,
    DISPATCH_FAILED,
    CANCELLED;

    public static final Set<DeliveryStatus> IN_PROGRESS = EnumSet.of(
        ASSIGNED, EN_ROUTE_TO_VENDOR, ARRIVED_AT_VENDOR, PICKED_UP, EN_ROUTE_TO_CUSTOMER, ARRIVED_AT_CUSTOMER);

    private static final Set<DeliveryStatus> PICKED_UP_OR_LATER = EnumSet.of(
        PICKED_UP, EN_ROUTE_TO_CUSTOMER, ARRIVED_AT_CUSTOMER, DELIVERED);

    private static final Set<DeliveryStatus> CANCELLABLE = EnumSet.of(
        UNASSIGNED, DISPATCH_FAILED, ASSIGNED, EN_ROUTE_TO_VENDOR, ARRIVED_AT_VENDOR);

    private static final Set<DeliveryStatus> RELEASABLE = EnumSet.of(ASSIGNED, EN_ROUTE_TO_VENDOR, ARRIVED_AT_VENDOR);

    private static final Set<DeliveryStatus> ACCEPTING_CODE = EnumSet.of(EN_ROUTE_TO_CUSTOMER, ARRIVED_AT_CUSTOMER);

    public boolean acceptsDeliveryCode() {
        return ACCEPTING_CODE.contains(this);
    }

    public boolean isInProgress() {
        return IN_PROGRESS.contains(this);
    }

    public boolean hasBeenPickedUp() {
        return PICKED_UP_OR_LATER.contains(this);
    }

    public boolean isCancellable() {
        return CANCELLABLE.contains(this);
    }

    public boolean isReleasable() {
        return RELEASABLE.contains(this);
    }

    public Optional<DeliveryStatus> nextStep() {
        return switch (this) {
            case ASSIGNED -> Optional.of(EN_ROUTE_TO_VENDOR);
            case EN_ROUTE_TO_VENDOR -> Optional.of(ARRIVED_AT_VENDOR);
            case ARRIVED_AT_VENDOR -> Optional.of(PICKED_UP);
            case PICKED_UP -> Optional.of(EN_ROUTE_TO_CUSTOMER);
            case EN_ROUTE_TO_CUSTOMER -> Optional.of(ARRIVED_AT_CUSTOMER);
            default -> Optional.empty();
        };
    }
}
