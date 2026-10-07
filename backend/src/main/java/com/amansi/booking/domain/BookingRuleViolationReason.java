package com.amansi.booking.domain;

public enum BookingRuleViolationReason {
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
