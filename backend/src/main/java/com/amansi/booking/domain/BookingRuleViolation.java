package com.amansi.booking.domain;

import com.amansi.platform.api.DomainException;

public class BookingRuleViolation extends DomainException {

    public enum Reason {
        SLOT_FULL,
        CLOSED,
        NOT_ON_THE_HOUR,
        TOO_SOON,
        TOO_FAR,
        PARTY_SIZE,
        NOT_ACCEPTING,
        UNKNOWN_DISH,
        INVALID_OPTIONS,
        PASSED
    }

    private final Reason reason;

    public BookingRuleViolation(Reason reason, String message) {
        super(message, "BOOKING_" + reason.name());
        this.reason = reason;
    }

    public Reason reason() {
        return reason;
    }
}
