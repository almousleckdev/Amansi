package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.PublicReview;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record ReviewsItemResponse(
    UUID id, String reviewerName, @Nullable String reviewerAvatarUrl, int rating, @Nullable String comment,
    List<String> imageUrls, Instant createdAt, @Nullable ReviewReplyResponse reply) {

    static ReviewsItemResponse from(PublicReview review) {
        return new ReviewsItemResponse(
            review.id(), review.reviewerName(), review.reviewerAvatarUrl(), review.rating(), review.comment(),
            review.imageUrls(), review.createdAt(), ReviewReplyResponse.from(review.reply()));
    }
}
