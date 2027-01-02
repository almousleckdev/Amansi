package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VendorReviewView(
    UUID id,
    UUID customerId,
    UUID locationId,
    String locationName,
    String reviewerName,
    int rating,
    ReviewKind kind,
    @Nullable VisitMarks marks,
    @Nullable String comment,
    Instant createdAt,
    boolean hidden,
    @Nullable VendorReply reply,
    boolean reportedByYou) {
}
