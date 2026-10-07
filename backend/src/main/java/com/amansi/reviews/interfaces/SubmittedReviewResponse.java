package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.Review;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record SubmittedReviewResponse(
    UUID id,
    UUID orderId,
    int rating,
    @Nullable String comment,
    @Nullable Integer driverRating,
    @Nullable String driverComment,
    List<String> imageUrls,
    Instant createdAt) {

    static SubmittedReviewResponse from(Review review) {
        var driver = review.driverFeedback();
        return new SubmittedReviewResponse(
            review.id(), review.orderId(), review.rating().value(), review.comment(),
            driver == null ? null : driver.rating().value(), driver == null ? null : driver.comment(),
            review.imageUrls(), review.createdAt());
    }
}
