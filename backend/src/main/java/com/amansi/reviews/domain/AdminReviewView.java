package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AdminReviewView(
    UUID id,
    UUID businessId,
    String businessName,
    UUID locationId,
    String locationName,
    UUID customerId,
    String reviewerName,
    int rating,
    ReviewKind kind,
    @Nullable VisitMarks marks,
    @Nullable String comment,
    @Nullable Integer driverRating,
    @Nullable String driverComment,
    Instant createdAt,
    @Nullable Instant hiddenAt,
    @Nullable String hiddenReason,
    @Nullable VendorReply reply,
    int openReports) {
}
