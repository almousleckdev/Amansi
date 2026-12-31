package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VisitOutcome(Attendance attendance, Instant markedAt, UUID markedBy, @Nullable Instant leftAt) {

    boolean isStillThere() {
        return attendance == Attendance.ARRIVED && leftAt == null;
    }

    VisitOutcome leaving(Instant now) {
        return new VisitOutcome(attendance, markedAt, markedBy, now);
    }
}
