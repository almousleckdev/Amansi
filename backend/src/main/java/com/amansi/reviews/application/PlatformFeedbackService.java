package com.amansi.reviews.application;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.reviews.domain.FeedbackAuthorType;
import com.amansi.reviews.domain.FeedbackKind;
import com.amansi.reviews.domain.FeedbackStatus;
import com.amansi.reviews.domain.FeedbackTopic;
import com.amansi.reviews.domain.ModerationNote;
import com.amansi.reviews.domain.PlatformFeedback;
import com.amansi.reviews.domain.PlatformFeedbackFilter;
import com.amansi.reviews.domain.PlatformFeedbackRepository;
import com.amansi.reviews.domain.PlatformFeedbackView;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class PlatformFeedbackService {

    private static final String RESOURCE = "PlatformFeedback";

    private final PlatformFeedbackRepository repository;
    private final CustomerProfileService customers;
    private final DriverCardQueryService drivers;
    private final AdminActionAuditor auditor;
    private final Clock clock;

    public PlatformFeedbackService(PlatformFeedbackRepository repository, CustomerProfileService customers, DriverCardQueryService drivers,
            AdminActionAuditor auditor, Clock clock) {
        this.repository = repository;
        this.customers = customers;
        this.drivers = drivers;
        this.auditor = auditor;
        this.clock = clock;
    }

    @Transactional
    public void submitAsCustomer(UUID customerId, FeedbackKind kind, FeedbackTopic topic, @Nullable Integer rating, @Nullable String message) {
        submit(FeedbackAuthorType.CUSTOMER, customerId, null, customerLabel(customerId), kind, topic, rating, message);
    }

    @Transactional
    public void submitAsDriver(UUID driverId, FeedbackKind kind, FeedbackTopic topic, @Nullable Integer rating, @Nullable String message) {
        submit(FeedbackAuthorType.DRIVER, driverId, null, driverLabel(driverId), kind, topic, rating, message);
    }

    @Transactional
    @TenantScoped
    public void submitAsVendor(UUID staffId, FeedbackKind kind, FeedbackTopic topic, @Nullable Integer rating, @Nullable String message) {
        var businessId = TenantContext.current().map(TenantId::value).orElseThrow(MissingTenantContextException::new);
        submit(FeedbackAuthorType.VENDOR, staffId, businessId, null, kind, topic, rating, message);
    }

    @RequiresPermission(Permission.REVIEW_READ)
    public Page<PlatformFeedbackView> search(PlatformFeedbackFilter filter, PageRequest pageRequest) {
        return repository.search(filter, pageRequest);
    }

    @RequiresPermission(Permission.REVIEW_MODERATE)
    public void close(UUID id, FeedbackStatus outcome, @Nullable String note) {
        if (outcome == FeedbackStatus.OPEN) {
            throw new IllegalArgumentException("choose how the feedback is closed");
        }
        var normalized = ModerationNote.optional(note);
        var adminId = auditor.currentAdminId().orElseThrow(() -> new IllegalStateException("no admin is signed in"));
        if (!repository.close(id, outcome, adminId, normalized, clock.instant())) {
            throw new ConflictException("this feedback was already handled or does not exist", "FEEDBACK_ALREADY_CLOSED", Map.of());
        }
        auditor.record("FEEDBACK_" + outcome.name(), RESOURCE, id.toString(), normalized == null ? outcome.name() : normalized);
    }

    private @Nullable String customerLabel(UUID customerId) {
        var summary = customers.summariesOf(List.of(customerId)).get(customerId);
        return summary == null ? null : summary.name();
    }

    private @Nullable String driverLabel(UUID driverId) {
        return drivers.find(driverId)
            .map(card -> (card.firstName() + " " + card.lastName()).trim())
            .filter(name -> !name.isEmpty())
            .orElse(null);
    }

    private void submit(
            FeedbackAuthorType authorType, UUID authorId, @Nullable UUID businessId, @Nullable String authorLabel, FeedbackKind kind,
            FeedbackTopic topic, @Nullable Integer rating, @Nullable String message) {
        repository.insert(PlatformFeedback.submit(authorType, authorId, businessId, authorLabel, kind, topic, rating, message, clock.instant()));
    }
}
