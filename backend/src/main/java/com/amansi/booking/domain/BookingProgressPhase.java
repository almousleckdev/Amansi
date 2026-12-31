package com.amansi.booking.domain;

import org.springframework.modulith.NamedInterface;

import java.time.Duration;
import java.time.Instant;

@NamedInterface
public enum BookingProgressPhase {
    TABLE_SOON,
    TIME_TO_LEAVE,
    TABLE_READY,
    CLOSED;

    public static final Duration SHOWN_BEFORE = Duration.ofHours(2);
    public static final Duration SHOWN_AFTER = Duration.ofMinutes(30);
    private static final Duration LEAVING_BEFORE = Duration.ofMinutes(30);

    public static BookingProgressPhase at(Instant now, Instant startsAt) {
        if (now.isBefore(startsAt.minus(SHOWN_BEFORE)) || !now.isBefore(startsAt.plus(SHOWN_AFTER))) {
            return CLOSED;
        }
        if (now.isBefore(startsAt.minus(LEAVING_BEFORE))) {
            return TABLE_SOON;
        }
        return now.isBefore(startsAt) ? TIME_TO_LEAVE : TABLE_READY;
    }
}
