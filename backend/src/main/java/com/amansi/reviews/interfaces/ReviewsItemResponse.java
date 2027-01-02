package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.PublicReview;
import com.amansi.reviews.domain.ReviewKind;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ReviewsItemResponse(
    UUID id, String reviewerName, @Nullable String reviewerAvatarUrl, int rating,
    ReviewKind kind, @Nullable VisitMarksResponse marks, @Nullable String comment,
    List<String> imageUrls, Instant createdAt, @Nullable ReviewReplyResponse reply) {

    static ReviewsItemResponse from(PublicReview review) {
        return new ReviewsItemResponse(
            review.id(), review.reviewerName(), review.reviewerAvatarUrl(), review.rating(),
            review.kind(), VisitMarksResponse.from(review.marks()), review.comment(),
            review.imageUrls(), review.createdAt(), ReviewReplyResponse.from(review.reply()));
    }
}
