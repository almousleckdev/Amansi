package com.amansi.cartordering.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VisitClosing(
    Instant closedAt, TableVisitOutcome outcome, long unpaidMinorUnits, @Nullable String reason, @Nullable UUID closedBy) {
}
