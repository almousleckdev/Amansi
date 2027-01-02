package com.amansi.booking.interfaces;

import com.amansi.booking.domain.TableWatch;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

public record TableWatchResponse(
    UUID id, UUID locationId, String businessName, String locationName, LocalDate date, int partySize, LocalTime from,
    LocalTime until, @Nullable Instant openingAt) {

    static TableWatchResponse from(TableWatch watch) {
        return new TableWatchResponse(
            watch.id(), watch.locationId(), watch.businessName(), watch.locationName(), watch.day(), watch.partySize(),
            watch.from(), watch.until(), watch.openingAt());
    }
}
