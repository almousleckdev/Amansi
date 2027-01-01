package com.amansi.cartordering.domain;

public enum TableOrderStatus {
    PENDING_PAYMENT,
    PLACED,
    ACCEPTED,
    PREPARING,
    SERVED,
    REJECTED,
    CANCELLED;

    public boolean isFinal() {
        return this == SERVED || isRefusedOrCancelled();
    }

    public boolean isRefusedOrCancelled() {
        return this == REJECTED || this == CANCELLED;
    }

    public boolean isAccepted() {
        return this == ACCEPTED || this == PREPARING || this == SERVED;
    }
}
