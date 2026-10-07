package com.amansi.reviews.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface ReviewAdminRepository {

    Page<AdminReviewView> search(AdminReviewFilter filter, PageRequest pageRequest);

    Optional<ReviewRef> find(UUID reviewId);

    boolean hide(UUID reviewId, UUID adminId, String reason, Instant now);

    boolean restore(UUID reviewId);

    boolean insertReport(ReviewReport report);

    Page<ReviewReportView> reports(@Nullable ReportStatus status, PageRequest pageRequest);

    Optional<ReviewReport> findReport(UUID reportId);

    boolean resolveReport(UUID reportId, ReportStatus outcome, UUID adminId, @Nullable String note, Instant now);

    int resolveOpenReportsOf(UUID reviewId, UUID adminId, @Nullable String note, Instant now);

    boolean hasReported(UUID reviewId, ReporterType type, UUID reporterId);
}
