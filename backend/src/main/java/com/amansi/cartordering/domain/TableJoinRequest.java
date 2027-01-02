package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public record TableJoinRequest(
    UUID id, UUID visitId, UUID businessId, UUID customerId, Instant askedAt, TableJoinStatus status) {

    public static final Duration LIFETIME = Duration.ofMinutes(5);
    private static final int MOST_REFUSALS = 2;
    private static final int MOST_REQUESTS = 5;

    public static TableJoinRequest ask(TableVisit visit, UUID customerId, List<TableJoinRequest> earlier, Instant now) {
        visit.requireOpen();
        var refusals = earlier.stream().filter(request -> request.status() == TableJoinStatus.REFUSED).count();
        if (refusals >= MOST_REFUSALS || earlier.size() >= MOST_REQUESTS) {
            throw new ConflictException("this table does not take new requests from you", "TABLE_JOIN_REFUSED", Map.of());
        }
        return new TableJoinRequest(
            UUID.randomUUID(), visit.id(), visit.businessId(), customerId, now, TableJoinStatus.WAITING);
    }

    public Instant expiresAt() {
        return askedAt.plus(LIFETIME);
    }

    public boolean isWaiting(Instant now) {
        return status == TableJoinStatus.WAITING && now.isBefore(expiresAt());
    }

    public TableJoinRequest answered(boolean welcome, Instant now) {
        if (!isWaiting(now)) {
            throw new ConflictException("this request is over", "TABLE_JOIN_OVER", Map.of());
        }
        return with(welcome ? TableJoinStatus.ACCEPTED : TableJoinStatus.REFUSED);
    }

    public boolean hasAnswer(boolean welcome) {
        return status == (welcome ? TableJoinStatus.ACCEPTED : TableJoinStatus.REFUSED);
    }

    private TableJoinRequest with(TableJoinStatus next) {
        return new TableJoinRequest(id, visitId, businessId, customerId, askedAt, next);
    }
}
