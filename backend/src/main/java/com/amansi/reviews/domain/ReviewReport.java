package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReviewReport(
    UUID id,
    UUID reviewId,
    UUID businessId,
    ReporterType reporterType,
    UUID reporterId,
    ReportReason reason,
    @Nullable String details,
    ReportStatus status,
    Instant createdAt,
    @Nullable Instant resolvedAt,
    @Nullable UUID resolvedBy,
    @Nullable String resolutionNote) {

    public static ReviewReport open(
            UUID reviewId, UUID businessId, ReporterType reporterType, UUID reporterId, ReportReason reason,
            @Nullable String details, Instant now) {
        return new ReviewReport(
            UUID.randomUUID(), reviewId, businessId, reporterType, reporterId, reason, ModerationNote.optional(details),
            ReportStatus.OPEN, now, null, null, null);
    }
}
