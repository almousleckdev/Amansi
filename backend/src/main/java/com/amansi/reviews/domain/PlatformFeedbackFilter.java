package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;

public record PlatformFeedbackFilter(
    List<FeedbackKind> kinds,
    @Nullable FeedbackAuthorType authorType,
    @Nullable FeedbackStatus status,
    @Nullable FeedbackTopic topic,
    @Nullable Integer rating,
    @Nullable String search,
    @Nullable Instant from,
    @Nullable Instant before) {

    public PlatformFeedbackFilter {
        if (kinds.isEmpty()) {
            throw new IllegalArgumentException("choose at least one kind of feedback");
        }
        if (rating != null && (rating < 1 || rating > 5)) {
            throw new IllegalArgumentException("the rating must be between 1 and 5");
        }
        if (from != null && before != null && !from.isBefore(before)) {
            throw new IllegalArgumentException("the end of the date range must be after its start");
        }
    }
}
