package com.amansi.booking.domain;

import com.amansi.platform.api.DomainException;

public class BookingRuleViolation extends DomainException {

    private final BookingRuleViolationReason reason;

    public BookingRuleViolation(BookingRuleViolationReason reason, String message) {
        super(message, "BOOKING_" + reason.name());
        this.reason = reason;
    }

    public BookingRuleViolationReason reason() {
        return reason;
    }
}
