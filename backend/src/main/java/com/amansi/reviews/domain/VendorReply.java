package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VendorReply(UUID reviewId, String body, Instant repliedAt, Instant updatedAt) {

    public static final int MAX_LENGTH = 1000;

    public static String normalized(@Nullable String body) {
        var trimmed = body == null ? "" : body.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_LENGTH) {
            throw new IllegalArgumentException("a reply must be 1 to " + MAX_LENGTH + " characters");
        }
        return trimmed;
    }
}
