package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

record AssignmentRow(
    UUID deliveryTaskId, AssignmentOutcome outcome, @Nullable String releaseReason,
    Instant assignedAt, @Nullable Instant endedAt) {
}
