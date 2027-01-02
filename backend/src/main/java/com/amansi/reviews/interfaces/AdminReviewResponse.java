package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.AdminReviewView;
import com.amansi.reviews.domain.ReviewKind;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AdminReviewResponse(
    UUID id,
    UUID businessId,
    String businessName,
    String locationName,
    String reviewerName,
    int rating,
    ReviewKind kind,
    @Nullable VisitMarksResponse marks,
    @Nullable String comment,
    @Nullable Integer driverRating,
    @Nullable String driverComment,
    Instant createdAt,
    boolean hidden,
    @Nullable String hiddenReason,
    @Nullable ReviewReplyResponse reply,
    int openReports) {

    static AdminReviewResponse from(AdminReviewView view) {
        return new AdminReviewResponse(
            view.id(), view.businessId(), view.businessName(), view.locationName(), view.reviewerName(), view.rating(),
            view.kind(), VisitMarksResponse.from(view.marks()),
            view.comment(), view.driverRating(), view.driverComment(), view.createdAt(), view.hiddenAt() != null,
            view.hiddenReason(), ReviewReplyResponse.from(view.reply()), view.openReports());
    }
}
