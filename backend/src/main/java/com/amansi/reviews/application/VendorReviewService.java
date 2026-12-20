package com.amansi.reviews.application;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.reviews.domain.ReportReason;
import com.amansi.reviews.domain.ReporterType;
import com.amansi.reviews.domain.ReviewAdminRepository;
import com.amansi.reviews.domain.ReviewReport;
import com.amansi.reviews.domain.VendorReply;
import com.amansi.reviews.domain.VendorReviewFilter;
import com.amansi.reviews.domain.VendorReviewRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.RequiresVendorPermission;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class VendorReviewService {

    private final VendorReviewRepository reviews;
    private final ReviewAdminRepository admin;
    private final CustomerProfileService customers;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public VendorReviewService(
            VendorReviewRepository reviews, ReviewAdminRepository admin, CustomerProfileService customers, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.reviews = reviews;
        this.admin = admin;
        this.customers = customers;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.REVIEW_READ)
    public VendorReviewList list(VendorReviewFilter filter, PageRequest pageRequest) {
        var businessId = currentBusiness();
        var page = reviews.list(businessId, filter, pageRequest);
        var avatars = customers.avatarUrlsOf(page.items().stream().map(review -> review.customerId()).toList());
        return new VendorReviewList(
            page.map(review -> new VendorReviewItem(review, avatars.get(review.customerId()))),
            reviews.summary(businessId));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.REVIEW_RESPOND)
    public VendorReply reply(UUID staffId, UUID reviewId, String body) {
        var businessId = currentBusiness();
        var review = reviews.findOwned(businessId, reviewId)
            .orElseThrow(() -> new ResourceNotFoundException("review not found"));
        if (review.hidden()) {
            throw new ConflictException("this review was removed by Naddina and can no longer be answered", "REVIEW_HIDDEN", Map.of());
        }
        var normalized = VendorReply.normalized(body);
        var now = clock.instant();
        reviews.saveReply(businessId, reviewId, normalized, staffId, now);
        events.publishEvent(new ReviewReplied(review.customerId(), reviewId));
        return new VendorReply(reviewId, normalized, now, now);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.REVIEW_RESPOND)
    public void report(UUID staffId, UUID reviewId, ReportReason reason, @Nullable String details) {
        var businessId = currentBusiness();
        var review = reviews.findOwned(businessId, reviewId)
            .orElseThrow(() -> new ResourceNotFoundException("review not found"));
        var report = ReviewReport.open(reviewId, review.businessId(), ReporterType.VENDOR, staffId, reason, details, clock.instant());
        if (!admin.insertReport(report)) {
            throw new ConflictException("you already reported this review", "ALREADY_REPORTED", Map.of());
        }
    }

    private static UUID currentBusiness() {
        return TenantContext.current().map(TenantId::value).orElseThrow(MissingTenantContextException::new);
    }
}
