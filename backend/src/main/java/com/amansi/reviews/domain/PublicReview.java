package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PublicReview(
    UUID id, UUID customerId, String reviewerName, @Nullable String reviewerAvatarUrl, int rating,
    ReviewKind kind, @Nullable VisitMarks marks,
    @Nullable String comment, List<String> imageUrls, Instant createdAt, @Nullable VendorReply reply) {

    public PublicReview withReviewerAvatarUrl(@Nullable String avatarUrl) {
        return new PublicReview(id, customerId, reviewerName, avatarUrl, rating, kind, marks, comment, imageUrls, createdAt, reply);
    }
}
