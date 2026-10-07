package com.amansi.booking.domain;

public enum BookingStatus {
    PENDING,
    ACCEPTED,
    DECLINED,
    CANCELLED;

    public boolean isOpen() {
        return this == PENDING || this == ACCEPTED;
    }
}
