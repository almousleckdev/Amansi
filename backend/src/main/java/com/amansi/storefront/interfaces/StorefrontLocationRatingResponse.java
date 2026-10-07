package com.amansi.storefront.interfaces;

import com.amansi.reviews.domain.RatingSummary;
import org.jspecify.annotations.Nullable;

public record StorefrontLocationRatingResponse(double average, long count) {

    static @Nullable StorefrontLocationRatingResponse of(RatingSummary summary) {
        return summary.hasReviews() ? new StorefrontLocationRatingResponse(summary.average(), summary.count()) : null;
    }
}
