package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.RatingSummary;
import java.util.Map;

public record ReviewsSummaryResponse(double average, long count, Map<Integer, Long> distribution) {

    public static ReviewsSummaryResponse from(RatingSummary summary) {
        return new ReviewsSummaryResponse(summary.average(), summary.count(), summary.distribution());
    }
}
