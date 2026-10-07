package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

public record ReviewReportView(
    ReviewReport report, String businessName, String reviewerName, int rating, @Nullable String comment,
    boolean reviewHidden) {
}
