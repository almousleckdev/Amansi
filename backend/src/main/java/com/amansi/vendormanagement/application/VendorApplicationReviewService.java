package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platform.storage.DocumentStorageService;
import com.amansi.platformadmin.application.AdminActionAuditor;
import com.amansi.platformadmin.application.CategoryQueryService;
import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.LocationAdminRepository;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class VendorApplicationReviewService {

    private static final String BUSINESS_RESOURCE = "Business";
    private static final Duration SIGNED_DOCUMENT_URL_TTL = Duration.ofMinutes(5);

    private final BusinessRepository businessRepository;
    private final VendorStaffAccountAuthRepository staffAccountRepository;
    private final LocationAdminRepository locationAdminRepository;
    private final BusinessAdminService businessAdminService;
    private final CategoryQueryService categoryQueryService;
    private final AdminActionAuditor auditor;
    private final SubscriptionService subscriptionService;
    private final ApplicationEventPublisher events;
    private final DocumentStorageService storage;

    public VendorApplicationReviewService(
            BusinessRepository businessRepository, VendorStaffAccountAuthRepository staffAccountRepository,
            LocationAdminRepository locationAdminRepository, BusinessAdminService businessAdminService, CategoryQueryService categoryQueryService,
            AdminActionAuditor auditor, SubscriptionService subscriptionService,
            ApplicationEventPublisher events, DocumentStorageService storage) {
        this.events = events;
        this.subscriptionService = subscriptionService;
        this.businessRepository = businessRepository;
        this.staffAccountRepository = staffAccountRepository;
        this.locationAdminRepository = locationAdminRepository;
        this.businessAdminService = businessAdminService;
        this.categoryQueryService = categoryQueryService;
        this.auditor = auditor;
        this.storage = storage;
    }

    @RequiresPermission(Permission.BUSINESS_READ)
    public List<VendorApplicationSummary> list(boolean includeDeleted) {
        return businessRepository.findAll().stream()
            .filter(business -> includeDeleted || business.status() != BusinessStatus.DELETED)
            .map(VendorApplicationReviewService::summaryOf)
            .sorted((left, right) -> right.submittedAt().compareTo(left.submittedAt()))
            .toList();
    }

    @RequiresPermission(Permission.BUSINESS_READ)
    public VendorApplicationDetail detail(UUID businessId) {
        var business = businessRepository.findById(TenantId.of(businessId))
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId));

        VendorApplicationOwner owner = null;
        if (business.ownerStaffAccountId() != null) {
            owner = staffAccountRepository.findById(business.ownerStaffAccountId())
                .map(account -> {
                    var identity = account.ownerIdentity();
                    return new VendorApplicationOwner(
                        account.phoneNumber().value(),
                        identity == null ? null : identity.fullName(),
                        identity == null ? null : identity.idDocumentType().name(),
                        identity == null ? null : signed(identity.idFrontUrl()),
                        identity == null ? null : signed(identity.idBackUrl()));
                })
                .orElse(null);
        }

        var categoryNames = categoryQueryService.refsOf(businessRepository.findCategoryIds(business.id())).stream()
            .map(CategoryRef::name)
            .toList();

        var locations = locationAdminRepository.findByBusinessId(business.id()).stream()
            .map(location -> new VendorApplicationLocation(
                location.name(), location.address(), location.city(), location.province(),
                location.geoPoint().latitude(), location.geoPoint().longitude(), location.deliveryRadiusMeters(),
                location.openingHours().days().stream()
                    .sorted(Comparator.comparing(schedule -> schedule.day()))
                    .map(schedule -> new VendorApplicationDayHours(schedule.day(), schedule.opensAt(), schedule.closesAt()))
                    .toList()))
            .toList();

        return new VendorApplicationDetail(
            summaryOf(business), business.businessPhoneNumber().value(), business.businessEmail().value(),
            signed(business.certificateDocumentUrl()), business.logoUrl(), owner, categoryNames, locations);
    }

    private @Nullable String signed(@Nullable String storedReference) {
        return storage.signedUrlFor(storedReference, SIGNED_DOCUMENT_URL_TTL);
    }

    @RequiresPermission(Permission.BUSINESS_APPROVE)
    @Transactional
    public void approve(UUID businessId) {
        StateTransitions.run(() -> businessAdminService.approve(TenantId.of(businessId)));
        subscriptionService.start(businessId);
        var business = businessOf(businessId);
        events.publishEvent(new VendorApplicationApproved(businessId, business.displayName(), business.businessEmail().value()));
    }

    @RequiresPermission(Permission.BUSINESS_REJECT)
    @Transactional
    public void reject(UUID businessId, String reason) {
        rejectApplication(businessId, reason, true);
    }

    @RequiresPermission(Permission.BUSINESS_REJECT)
    @Transactional
    public void reject(UUID businessId, String reason, boolean allowResubmission) {
        rejectApplication(businessId, reason, allowResubmission);
    }

    private void rejectApplication(UUID businessId, String reason, boolean allowResubmission) {
        StateTransitions.run(() -> businessAdminService.reject(TenantId.of(businessId), reason, allowResubmission));
        auditor.record("BUSINESS_REJECTED", BUSINESS_RESOURCE, businessId.toString(), reason);
        var business = businessOf(businessId);
        events.publishEvent(new VendorApplicationRejected(
            businessId, business.displayName(), business.businessEmail().value(), reason.trim(), allowResubmission));
    }

    @RequiresPermission(Permission.BUSINESS_SUSPEND)
    @Transactional
    public void suspend(UUID businessId, String reason) {
        StateTransitions.run(() -> businessAdminService.suspend(TenantId.of(businessId), reason));
        auditor.record("BUSINESS_SUSPENDED", BUSINESS_RESOURCE, businessId.toString(), reason);
        var business = businessOf(businessId);
        events.publishEvent(new VendorBusinessSuspended(
            businessId, business.displayName(), business.businessEmail().value(), reason.trim()));
    }

    @RequiresPermission(Permission.BUSINESS_REACTIVATE)
    @Transactional
    public void reactivate(UUID businessId) {
        if (subscriptionService.lapsedAmong(List.of(businessId)).contains(businessId)) {
            throw new ConflictException(
                "the restaurant's subscription is unpaid, record the payment to reactivate it", "SUBSCRIPTION_UNPAID", Map.of());
        }
        StateTransitions.run(() -> businessAdminService.reactivate(TenantId.of(businessId)));
        var business = businessOf(businessId);
        events.publishEvent(new VendorBusinessReactivated(businessId, business.displayName(), business.businessEmail().value()));
    }

    @RequiresPermission(Permission.BUSINESS_DEACTIVATE)
    @Transactional
    public void deactivate(UUID businessId, String reason) {
        StateTransitions.run(() -> businessAdminService.deactivate(TenantId.of(businessId), reason));
        auditor.record("BUSINESS_DEACTIVATED", BUSINESS_RESOURCE, businessId.toString(), reason);
        var business = businessOf(businessId);
        events.publishEvent(new VendorBusinessDeactivated(
            businessId, business.displayName(), business.businessEmail().value(), reason.trim()));
    }

    @RequiresPermission(Permission.BUSINESS_DELETE)
    public void delete(UUID businessId, String reason) {
        StateTransitions.run(() -> businessAdminService.delete(TenantId.of(businessId), reason));
        auditor.record("BUSINESS_DELETED", BUSINESS_RESOURCE, businessId.toString(), reason);
    }

    private Business businessOf(UUID businessId) {
        return businessRepository.findById(TenantId.of(businessId))
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId));
    }

    private static VendorApplicationSummary summaryOf(Business business) {
        return new VendorApplicationSummary(
            business.id().value(), business.legalName(), business.displayName(), business.businessType(),
            business.status(), business.rejectionReason(), business.statusReason(), business.resubmissionCount(),
            business.resubmissionAllowed(), business.createdAt());
    }

}
