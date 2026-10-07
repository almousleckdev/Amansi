package com.amansi.reviews.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.reviews.domain.AdminReviewFilter;
import com.amansi.reviews.domain.AdminReviewView;
import com.amansi.reviews.domain.ModerationNote;
import com.amansi.reviews.domain.ReportStatus;
import com.amansi.reviews.domain.ReviewAdminRepository;
import com.amansi.reviews.domain.ReviewReportView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class ReviewModerationService {

    private static final String RESOURCE = "Review";
    private static final String DEFAULT_REASON = "Removed after a report";

    private final ReviewAdminRepository repository;
    private final AdminActionAuditor auditor;
    private final TransactionTemplate transaction;
    private final Clock clock;

    public ReviewModerationService(
            ReviewAdminRepository repository, AdminActionAuditor auditor,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, Clock clock) {
        this.repository = repository;
        this.auditor = auditor;
        this.transaction = transaction;
        this.clock = clock;
    }

    @RequiresPermission(Permission.REVIEW_READ)
    public Page<AdminReviewView> search(AdminReviewFilter filter, PageRequest pageRequest) {
        return repository.search(filter, pageRequest);
    }

    @RequiresPermission(Permission.REVIEW_READ)
    public Page<ReviewReportView> reports(@Nullable ReportStatus status, PageRequest pageRequest) {
        return repository.reports(status, pageRequest);
    }

    @RequiresPermission(Permission.REVIEW_MODERATE)
    public void hide(UUID reviewId, String reason) {
        var normalized = ModerationNote.required(reason);
        var adminId = currentAdmin();
        transaction.executeWithoutResult(status -> hideAndResolve(reviewId, adminId, normalized));
        auditor.record("REVIEW_HIDDEN", RESOURCE, reviewId.toString(), normalized);
    }

    @RequiresPermission(Permission.REVIEW_MODERATE)
    public void restore(UUID reviewId) {
        var review = repository.find(reviewId).orElseThrow(() -> new ResourceNotFoundException("review not found"));
        if (!review.hidden() || !repository.restore(reviewId)) {
            throw new ConflictException("this review is not hidden", "REVIEW_NOT_HIDDEN", Map.of());
        }
        auditor.record("REVIEW_RESTORED", RESOURCE, reviewId.toString(), null);
    }

    @RequiresPermission(Permission.REVIEW_MODERATE)
    public void resolve(UUID reportId, ReportResolution resolution, @Nullable String note) {
        var normalizedNote = ModerationNote.optional(note);
        var adminId = currentAdmin();
        var report = repository.findReport(reportId).orElseThrow(() -> new ResourceNotFoundException("report not found"));
        if (report.status() != ReportStatus.OPEN) {
            throw new ConflictException("this report was already handled", "REPORT_ALREADY_HANDLED", Map.of());
        }
        transaction.executeWithoutResult(status -> {
            switch (resolution) {
                case HIDE_REVIEW -> hideAndResolve(report.reviewId(), adminId, normalizedNote == null ? DEFAULT_REASON : normalizedNote);
                case DISMISS -> {
                    if (!repository.resolveReport(reportId, ReportStatus.DISMISSED, adminId, normalizedNote, clock.instant())) {
                        throw new ConflictException("this report was already handled", "REPORT_ALREADY_HANDLED", Map.of());
                    }
                }
            }
        });
        auditor.record(
            resolution == ReportResolution.HIDE_REVIEW ? "REVIEW_REPORT_ACCEPTED" : "REVIEW_REPORT_DISMISSED",
            RESOURCE, report.reviewId().toString(), normalizedNote);
    }

    private void hideAndResolve(UUID reviewId, UUID adminId, String reason) {
        var review = repository.find(reviewId).orElseThrow(() -> new ResourceNotFoundException("review not found"));
        var now = clock.instant();
        if (!review.hidden() && !repository.hide(reviewId, adminId, reason, now)) {
            throw new ConflictException("the review changed, please try again", "REVIEW_CHANGED", Map.of());
        }
        repository.resolveOpenReportsOf(reviewId, adminId, reason, now);
    }

    private UUID currentAdmin() {
        return auditor.currentAdminId().orElseThrow(() -> new IllegalStateException("no admin is signed in"));
    }
}
