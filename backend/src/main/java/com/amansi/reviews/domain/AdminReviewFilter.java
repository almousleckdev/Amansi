package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record AdminReviewFilter(
    @Nullable ReviewVisibility visibility,
    @Nullable Integer rating,
    @Nullable String search,
    boolean reportedOnly,
    @Nullable Instant from,
    @Nullable Instant before,
    boolean riderOnly) {

    public AdminReviewFilter {
        if (rating != null && (rating < 1 || rating > 5)) {
            throw new IllegalArgumentException("the rating must be between 1 and 5");
        }
        if (from != null && before != null && !from.isBefore(before)) {
            throw new IllegalArgumentException("the end of the date range must be after its start");
        }
    }
}
