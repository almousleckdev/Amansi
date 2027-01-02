package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.VendorReviewItem;
import com.amansi.reviews.domain.ReviewKind;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VendorReviewResponse(
    UUID id,
    String reviewerName,
    @Nullable String reviewerAvatarUrl,
    String locationName,
    int rating,
    ReviewKind kind,
    @Nullable VisitMarksResponse marks,
    @Nullable String comment,
    Instant createdAt,
    boolean hidden,
    @Nullable ReviewReplyResponse reply,
    boolean reportedByYou) {

    static VendorReviewResponse from(VendorReviewItem item) {
        var review = item.review();
        return new VendorReviewResponse(
            review.id(), review.reviewerName(), item.reviewerAvatarUrl(), review.locationName(), review.rating(),
            review.kind(), VisitMarksResponse.from(review.marks()),
            review.comment(), review.createdAt(), review.hidden(), ReviewReplyResponse.from(review.reply()),
            review.reportedByYou());
    }
}
