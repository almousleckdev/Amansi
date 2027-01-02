package com.amansi.booking.domain;

public enum PartyStatus {
    WAITING,
    PROPOSED,
    ACCEPTED,
    DECLINED,
    CANCELLED,
    EXPIRED;

    public boolean isOpen() {
        return this == WAITING || this == PROPOSED;
    }
}
