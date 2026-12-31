package com.amansi.booking.domain;

import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;

record AttendanceWindow(Instant startsAt, Instant endsAt, ZoneId zone) {

    private static final Duration ARRIVAL_BEFORE_START = Duration.ofHours(1);
    private static final Duration PATIENCE_AFTER_START = Duration.ofMinutes(15);

    boolean isOpenForArrivalAt(Instant now) {
        return !now.isBefore(startsAt.minus(ARRIVAL_BEFORE_START));
    }

    boolean isOpenForNoShowAt(Instant now) {
        return !now.isBefore(startsAt.plus(PATIENCE_AFTER_START));
    }

    boolean isOverAt(Instant now) {
        var lastDay = endsAt.minusNanos(1).atZone(zone).toLocalDate();
        return !now.isBefore(lastDay.plusDays(1).atStartOfDay(zone).toInstant());
    }

    void requireArrivalAt(Instant now) {
        requireOpen(isOpenForArrivalAt(now));
        requireSameDay(now);
    }

    void requireNoShowAt(Instant now) {
        requireOpen(isOpenForNoShowAt(now));
        requireSameDay(now);
    }

    void requireSameDay(Instant now) {
        if (isOverAt(now)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.DAY_OVER, "the day of this booking is over");
        }
    }

    private static void requireOpen(boolean open) {
        if (!open) {
            throw new BookingRuleViolation(BookingRuleViolationReason.TOO_EARLY, "it is too early to record this");
        }
    }
}
