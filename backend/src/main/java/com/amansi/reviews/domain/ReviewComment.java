package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

final class ReviewComment {

    static final int MAX_LENGTH = 1000;

    private ReviewComment() {
    }

    static @Nullable String normalize(@Nullable String comment) {
        if (comment == null || comment.isBlank()) {
            return null;
        }
        var trimmed = comment.trim();
        if (trimmed.length() > MAX_LENGTH) {
            throw new IllegalArgumentException("the comment must be at most " + MAX_LENGTH + " characters");
        }
        return trimmed;
    }
}
