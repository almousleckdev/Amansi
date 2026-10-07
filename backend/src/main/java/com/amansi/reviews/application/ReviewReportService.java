package com.amansi.reviews.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.ReportReason;
import com.amansi.reviews.domain.ReporterType;
import com.amansi.reviews.domain.ReviewAdminRepository;
import com.amansi.reviews.domain.ReviewReport;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class ReviewReportService {

    private final ReviewAdminRepository admin;
    private final Clock clock;

    public ReviewReportService(ReviewAdminRepository admin, Clock clock) {
        this.admin = admin;
        this.clock = clock;
    }

    public void reportAsCustomer(UUID customerId, UUID reviewId, ReportReason reason, @Nullable String details) {
        var review = admin.find(reviewId)
            .filter(found -> !found.hidden())
            .orElseThrow(() -> new ResourceNotFoundException("review not found"));
        if (review.customerId().equals(customerId)) {
            throw new ConflictException("you cannot report your own review", "OWN_REVIEW", Map.of());
        }
        var report = ReviewReport.open(reviewId, review.businessId(), ReporterType.CUSTOMER, customerId, reason, details, clock.instant());
        if (!admin.insertReport(report)) {
            throw new ConflictException("you already reported this review", "ALREADY_REPORTED", Map.of());
        }
    }
}
