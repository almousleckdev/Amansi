package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DriverFeedback(UUID driverId, Rating rating, @Nullable String comment) {

    public DriverFeedback {
        comment = ReviewComment.normalize(comment);
    }
}
