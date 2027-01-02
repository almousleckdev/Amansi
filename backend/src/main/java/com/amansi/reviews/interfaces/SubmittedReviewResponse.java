package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewKind;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record SubmittedReviewResponse(
    UUID id,
    @Nullable UUID orderId,
    @Nullable UUID visitId,
    ReviewKind kind,
    int rating,
    @Nullable VisitMarksResponse marks,
    @Nullable String comment,
    @Nullable Integer driverRating,
    @Nullable String driverComment,
    List<String> imageUrls,
    Instant createdAt) {

    static SubmittedReviewResponse from(Review review) {
        var driver = review.driverFeedback();
        return new SubmittedReviewResponse(
            review.id(), review.subject().orderId(), review.subject().visitId(), review.subject().kind(), review.rating().value(), VisitMarksResponse.from(review.marks()), review.comment(),
            driver == null ? null : driver.rating().value(), driver == null ? null : driver.comment(),
            review.imageUrls(), review.createdAt());
    }
}
