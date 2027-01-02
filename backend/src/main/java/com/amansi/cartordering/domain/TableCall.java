package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record TableCall(
    UUID id, UUID visitId, UUID businessId, UUID customerId, TableCallReason reason, Instant calledAt,
    @Nullable Instant answeredAt) {

    private static final Duration PAUSE = Duration.ofMinutes(2);

    public static TableCall ring(
            TableVisit visit, TableBill bill, @Nullable TableCall latest, UUID customerId, TableCallReason reason, Instant now) {
        visit.requireOpen();
        if (!bill.hasReachedTheRestaurant()) {
            throw new ConflictException("order first, then call the waiter", "TABLE_CALL_TOO_EARLY", Map.of());
        }
        if (latest != null && latest.isOpen()) {
            throw new ConflictException("the waiter was already called", "TABLE_ALREADY_CALLED", Map.of());
        }
        if (latest != null && now.isBefore(latest.nextCallAt())) {
            throw new ConflictException("the waiter is on the way", "TABLE_WAITER_COMING", Map.of());
        }
        return new TableCall(UUID.randomUUID(), visit.id(), visit.businessId(), customerId, reason, now, null);
    }

    public boolean isOpen() {
        return answeredAt == null;
    }

    public Instant nextCallAt() {
        return answeredAt == null ? Instant.MAX : answeredAt.plus(PAUSE);
    }
}
