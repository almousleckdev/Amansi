package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.ReviewQueryService.LocationReviews;
import com.amansi.reviews.domain.PublicReview;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.sharedkernel.Page;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public record ReviewsResponse(Summary summary, Page<Item> reviews) {

    public record Summary(double average, long count, Map<Integer, Long> distribution) {

        public static Summary from(RatingSummary summary) {
            return new Summary(summary.average(), summary.count(), summary.distribution());
        }
    }

    public record Item(UUID id, String reviewerName, int rating, @Nullable String comment, Instant createdAt) {

        static Item from(PublicReview review) {
            return new Item(review.id(), review.reviewerName(), review.rating(), review.comment(), review.createdAt());
        }
    }

    public static ReviewsResponse from(LocationReviews reviews) {
        return new ReviewsResponse(Summary.from(reviews.summary()), reviews.reviews().map(Item::from));
    }
}
