package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.ZoneId;

public enum LocationAvailability {
    OPEN,
    CLOSED,
    TEMPORARILY_UNAVAILABLE,
    OUTSIDE_OPENING_HOURS;

    public static LocationAvailability of(LocationStatus status, @Nullable OpeningHours hours, Instant now, ZoneId zone) {
        return switch (status) {
            case CLOSED -> CLOSED;
            case TEMPORARILY_UNAVAILABLE -> TEMPORARILY_UNAVAILABLE;
            case OPEN -> hours != null && hours.isOpenAt(now, zone) ? OPEN : OUTSIDE_OPENING_HOURS;
        };
    }
}
