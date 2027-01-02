package com.amansi.cartordering.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TablePerson(
    UUID id, UUID visitId, UUID businessId, UUID locationId, UUID customerId, Instant joinedAt, @Nullable Instant leftAt,
    @Nullable Instant cashAskedAt) {

    public static TablePerson seated(TableVisit visit, UUID customerId, Instant now) {
        return new TablePerson(
            UUID.randomUUID(), visit.id(), visit.businessId(), visit.locationId(), customerId, now, null, null);
    }

    public boolean isPresent() {
        return leftAt == null;
    }
}
