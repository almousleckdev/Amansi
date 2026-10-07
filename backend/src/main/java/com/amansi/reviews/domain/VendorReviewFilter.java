package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

public record VendorReviewFilter(@Nullable Integer rating, @Nullable Boolean answered) {

    public VendorReviewFilter {
        if (rating != null && (rating < 1 || rating > 5)) {
            throw new IllegalArgumentException("the rating must be between 1 and 5");
        }
    }
}
