package com.amansi.booking.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.UUID;

public record TableWatch(
    UUID id, UUID customerId, UUID businessId, UUID locationId, String businessName, String locationName, LocalDate day,
    int partySize, LocalTime from, LocalTime until, Instant createdAt, @Nullable Instant openingAt) {

    public static final int MOST_OPEN = 5;
    public static final int MOST_ALERTS = 3;

    public TableWatch {
        if (until.isBefore(from)) {
            throw new IllegalArgumentException("the last hour comes after the first one");
        }
    }

    public boolean covers(Instant startsAt, ZoneId zone) {
        var time = startsAt.atZone(zone).toLocalTime();
        return !time.isBefore(from) && !time.isAfter(until);
    }
}
