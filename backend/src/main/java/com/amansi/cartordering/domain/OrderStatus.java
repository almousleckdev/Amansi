package com.amansi.cartordering.domain;

public enum OrderStatus {
    PENDING_PAYMENT,
    PLACED,
    ACCEPTED,
    REJECTED,
    PREPARING,
    READY_FOR_PICKUP,
    DELIVERED,
    CANCELLED
}
