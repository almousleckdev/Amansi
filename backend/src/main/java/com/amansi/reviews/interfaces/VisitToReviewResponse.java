package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.VisitToReview;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record VisitToReviewResponse(
    UUID id, UUID locationId, String restaurantName, @Nullable String restaurantLogoUrl, Instant endedAt,
    Instant reviewableUntil) {

    static VisitToReviewResponse from(VisitToReview pending) {
        var visit = pending.visit();
        return new VisitToReviewResponse(
            visit.id(), visit.locationId(), visit.businessName(), pending.restaurantLogoUrl(), visit.endedAt(),
            visit.reviewableUntil());
    }
}
