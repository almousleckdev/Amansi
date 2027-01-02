package com.amansi.booking.domain;

public enum BookingRuleViolationReason {
    SLOT_FULL,
    CLOSED,
    NOT_ON_THE_HALF_HOUR,
    TOO_SOON,
    TOO_FAR,
    PARTY_SIZE,
    NOT_ACCEPTING,
    UNKNOWN_DISH,
    INVALID_OPTIONS,
    PASSED,
    UNKNOWN_TABLE,
    TABLE_TAKEN,
    TABLES_TOO_SMALL,
    TOO_EARLY,
    DAY_OVER,
    TABLE_IS_FREE,
    TOO_MANY_WATCHES,
    UNKNOWN_EXTRA,
    EXTRA_TOO_LATE,
    TOO_MANY_PARTIES
}
