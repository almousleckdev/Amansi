package com.amansi.deliverydispatch.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record DriverHistoryEntry(
    DeliveryTask task,
    AssignmentOutcome outcome,
    @Nullable String releaseReason,
    Instant assignedAt,
    @Nullable Instant endedAt) {
}
