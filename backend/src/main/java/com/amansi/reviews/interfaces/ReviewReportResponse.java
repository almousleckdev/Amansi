package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.ReviewReportView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record ReviewReportResponse(
    UUID id,
    UUID reviewId,
    String businessName,
    String reporterType,
    String reason,
    @Nullable String details,
    String status,
    Instant createdAt,
    @Nullable Instant resolvedAt,
    @Nullable String resolutionNote,
    String reviewerName,
    int rating,
    @Nullable String comment,
    boolean reviewHidden) {

    static ReviewReportResponse from(ReviewReportView view) {
        var report = view.report();
        return new ReviewReportResponse(
            report.id(), report.reviewId(), view.businessName(), report.reporterType().name(), report.reason().name(),
            report.details(), report.status().name(), report.createdAt(), report.resolvedAt(), report.resolutionNote(),
            view.reviewerName(), view.rating(), view.comment(), view.reviewHidden());
    }
}
