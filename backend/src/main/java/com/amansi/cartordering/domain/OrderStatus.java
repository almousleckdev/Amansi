package com.amansi.cartordering.domain;

public enum OrderStatus {
    PENDING_PAYMENT,
    PLACED,
    ACCEPTED,
    REJECTED,
    PREPARING,
    READY_FOR_PICKUP,
    DELIVERED,
    CANCELLED;

    public boolean cancellableByCustomer() {
        return this == PENDING_PAYMENT || this == PLACED || this == ACCEPTED || this == PREPARING
            || this == READY_FOR_PICKUP;
    }

    public boolean allowsDeliveryDetailsChange() {
        return this == PLACED || this == ACCEPTED || this == PREPARING || this == READY_FOR_PICKUP;
    }

    public boolean isFinal() {
        return this == DELIVERED || this == REJECTED || this == CANCELLED;
    }

    public boolean awaitsRider() {
        return this == ACCEPTED || this == PREPARING || this == READY_FOR_PICKUP;
    }
}
