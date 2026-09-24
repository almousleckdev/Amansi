package com.amansi.vendormanagement.application;

import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.CategoryService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.LocationAdminRepository;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalTime;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

@Service
public class VendorApplicationReviewService {

    private final BusinessRepository businessRepository;
    private final VendorStaffAccountAuthRepository staffAccountRepository;
    private final LocationAdminRepository locationAdminRepository;
    private final BusinessAdminService businessAdminService;
    private final CategoryService categoryService;

    public VendorApplicationReviewService(
            BusinessRepository businessRepository, VendorStaffAccountAuthRepository staffAccountRepository,
            LocationAdminRepository locationAdminRepository, BusinessAdminService businessAdminService, CategoryService categoryService) {
        this.businessRepository = businessRepository;
        this.staffAccountRepository = staffAccountRepository;
        this.locationAdminRepository = locationAdminRepository;
        this.businessAdminService = businessAdminService;
        this.categoryService = categoryService;
    }

    @RequiresPermission(Permission.BUSINESS_READ)
    public List<VendorApplicationSummary> list() {
        return businessRepository.findAll().stream()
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
                        identity == null ? null : identity.idFrontUrl(),
                        identity == null ? null : identity.idBackUrl());
                })
                .orElse(null);
        }

        var categoryNames = categoryService.namesOf(businessRepository.findCategoryIds(business.id()));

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
            business.certificateDocumentUrl(), business.logoUrl(), owner, categoryNames, locations);
    }

    @RequiresPermission(Permission.BUSINESS_APPROVE)
    public void approve(UUID businessId) {
        transition(() -> businessAdminService.approve(TenantId.of(businessId)));
    }

    @RequiresPermission(Permission.BUSINESS_REJECT)
    public void reject(UUID businessId, String reason) {
        transition(() -> businessAdminService.reject(TenantId.of(businessId), reason));
    }

    @RequiresPermission(Permission.BUSINESS_SUSPEND)
    public void suspend(UUID businessId) {
        transition(() -> businessAdminService.suspend(TenantId.of(businessId)));
    }

    @RequiresPermission(Permission.BUSINESS_REACTIVATE)
    public void reactivate(UUID businessId) {
        transition(() -> businessAdminService.reactivate(TenantId.of(businessId)));
    }

    @RequiresPermission(Permission.BUSINESS_DEACTIVATE)
    public void deactivate(UUID businessId) {
        transition(() -> businessAdminService.deactivate(TenantId.of(businessId)));
    }

    private static void transition(Runnable action) {
        try {
            action.run();
        } catch (IllegalStateException e) {
            throw new DomainException(e.getMessage());
        }
    }

    private static VendorApplicationSummary summaryOf(Business business) {
        return new VendorApplicationSummary(
            business.id().value(), business.legalName(), business.displayName(), business.businessType(),
            business.status(), business.rejectionReason(), business.createdAt());
    }

    public record VendorApplicationSummary(
        UUID id, String legalName, String displayName, BusinessType businessType, BusinessStatus status,
        @Nullable String rejectionReason, Instant submittedAt) {
    }

    public record VendorApplicationOwner(
        String phoneNumber, String fullName, String idDocumentType, String idFrontUrl, String idBackUrl) {
    }

    public record VendorApplicationDayHours(DayOfWeek dayOfWeek, LocalTime opensAt, LocalTime closesAt) {
    }

    public record VendorApplicationLocation(
        String name, String address, String city, String province, double latitude, double longitude,
        int deliveryRadiusMeters, List<VendorApplicationDayHours> openingHours) {
    }

    public record VendorApplicationDetail(
        VendorApplicationSummary summary, String businessPhoneNumber, String businessEmail,
        String certificateDocumentUrl, String logoUrl, VendorApplicationOwner owner, List<String> categories,
        List<VendorApplicationLocation> locations) {
    }
}
