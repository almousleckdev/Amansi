package com.amansi.vendormanagement.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Business {

    private final TenantId id;
    private String legalName;
    private String displayName;
    private PhoneNumber businessPhoneNumber;
    private Email businessEmail;
    private BusinessStatus status;
    private BusinessType businessType;
    private @Nullable String certificateDocumentUrl;
    private @Nullable String logoUrl;
    private @Nullable String coverImageUrl;
    private @Nullable String description;
    private @Nullable UUID ownerStaffAccountId;
    private @Nullable String rejectionReason;
    private @Nullable String statusReason;
    private boolean resubmissionAllowed;
    private int resubmissionCount;
    private final Instant createdAt;
    private Instant updatedAt;
    private @Nullable Instant approvedAt;

    private Business(
            TenantId id, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessStatus status, BusinessType businessType,
            @Nullable String certificateDocumentUrl, @Nullable String logoUrl, @Nullable String coverImageUrl,
            @Nullable String description,
            @Nullable UUID ownerStaffAccountId, @Nullable String rejectionReason, @Nullable String statusReason,
            boolean resubmissionAllowed, int resubmissionCount, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.legalName = legalName;
        this.displayName = displayName;
        this.businessPhoneNumber = businessPhoneNumber;
        this.businessEmail = businessEmail;
        this.status = status;
        this.businessType = businessType;
        this.certificateDocumentUrl = certificateDocumentUrl;
        this.logoUrl = logoUrl;
        this.coverImageUrl = coverImageUrl;
        this.description = description;
        this.ownerStaffAccountId = ownerStaffAccountId;
        this.rejectionReason = rejectionReason;
        this.statusReason = statusReason;
        this.resubmissionAllowed = resubmissionAllowed;
        this.resubmissionCount = resubmissionCount;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Business registerPendingReview(
            String legalName, String displayName, PhoneNumber businessPhoneNumber, Email businessEmail,
            BusinessType businessType, Instant now) {
        return new Business(TenantId.generate(), legalName, displayName, businessPhoneNumber, businessEmail,
            BusinessStatus.PENDING_REVIEW, businessType, null, null, null, null, null, null, null, true, 0, now, now);
    }

    public static Business reconstitute(
            TenantId id, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessStatus status, BusinessType businessType,
            @Nullable String certificateDocumentUrl, @Nullable String logoUrl, @Nullable String coverImageUrl,
            @Nullable String description,
            @Nullable UUID ownerStaffAccountId, @Nullable String rejectionReason, @Nullable String statusReason,
            boolean resubmissionAllowed, int resubmissionCount, Instant createdAt, Instant updatedAt,
            @Nullable Instant approvedAt) {
        var business = new Business(id, legalName, displayName, businessPhoneNumber, businessEmail, status, businessType,
            certificateDocumentUrl, logoUrl, coverImageUrl, description, ownerStaffAccountId, rejectionReason, statusReason,
            resubmissionAllowed, resubmissionCount, createdAt, updatedAt);
        business.approvedAt = approvedAt;
        return business;
    }

    public void approve(Instant now) {
        if (status != BusinessStatus.PENDING_REVIEW) {
            throw new InvalidStateTransitionException("cannot approve a business with status " + status);
        }
        status = BusinessStatus.ACTIVE;
        approvedAt = now;
        updatedAt = now;
    }

    public void reject(String reason, Instant now) {
        reject(reason, true, now);
    }

    public void resubmit(Instant now) {
        if (status != BusinessStatus.REJECTED) {
            throw new InvalidStateTransitionException("cannot resubmit a business with status " + status);
        }
        if (!resubmissionAllowed) {
            throw new DomainException("this application was declined and cannot be resubmitted");
        }
        status = BusinessStatus.PENDING_REVIEW;
        rejectionReason = null;
        resubmissionCount++;
        updatedAt = now;
    }

    public void reviseRegistration(
            String legalName, String displayName, PhoneNumber businessPhoneNumber, Email businessEmail,
            BusinessType businessType, Instant now) {
        if (!canResubmit()) {
            throw new DomainException("the application can only be changed while it is rejected and may be resubmitted");
        }
        this.legalName = legalName;
        this.displayName = displayName;
        this.businessPhoneNumber = businessPhoneNumber;
        this.businessEmail = businessEmail;
        this.businessType = businessType;
        updatedAt = now;
    }

    public boolean canResubmit() {
        return status == BusinessStatus.REJECTED && resubmissionAllowed;
    }

    public void reject(String reason, boolean allowResubmission, Instant now) {
        if (status != BusinessStatus.PENDING_REVIEW) {
            throw new InvalidStateTransitionException("cannot reject a business with status " + status);
        }
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("a rejection reason is required");
        }
        status = BusinessStatus.REJECTED;
        rejectionReason = reason.trim();
        resubmissionAllowed = allowResubmission;
        updatedAt = now;
    }

    public void suspend(String reason, Instant now) {
        if (status != BusinessStatus.ACTIVE) {
            throw new InvalidStateTransitionException("cannot suspend a business with status " + status);
        }
        statusReason = requireReason(reason);
        status = BusinessStatus.SUSPENDED;
        updatedAt = now;
    }

    public void reactivate(Instant now) {
        if (status != BusinessStatus.SUSPENDED) {
            throw new InvalidStateTransitionException("cannot reactivate a business with status " + status);
        }
        status = BusinessStatus.ACTIVE;
        statusReason = null;
        updatedAt = now;
    }

    public void deactivate(String reason, Instant now) {
        if (status != BusinessStatus.ACTIVE && status != BusinessStatus.SUSPENDED) {
            throw new InvalidStateTransitionException("cannot deactivate a business with status " + status);
        }
        statusReason = requireReason(reason);
        status = BusinessStatus.DEACTIVATED;
        updatedAt = now;
    }

    public void delete(String reason, Instant now) {
        if (status == BusinessStatus.DELETED) {
            throw new InvalidStateTransitionException("the business has already been deleted");
        }
        statusReason = requireReason(reason);
        status = BusinessStatus.DELETED;
        updatedAt = now;
    }

    private static String requireReason(String reason) {
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("a reason is required");
        }
        return reason.trim();
    }

    public void assignOwner(UUID staffAccountId, Instant now) {
        this.ownerStaffAccountId = staffAccountId;
        this.updatedAt = now;
    }

    public void attachCertificate(String url, Instant now) {
        this.certificateDocumentUrl = url;
        this.updatedAt = now;
    }

    public void updateProfile(
            String displayName, @Nullable String description, PhoneNumber businessPhoneNumber, Email businessEmail,
            Instant now) {
        if (displayName == null || displayName.isBlank()) {
            throw new IllegalArgumentException("display name must not be blank");
        }
        this.displayName = displayName.trim();
        this.description = description == null || description.isBlank() ? null : description.trim();
        this.businessPhoneNumber = businessPhoneNumber;
        this.businessEmail = businessEmail;
        this.updatedAt = now;
    }

    public void attachLogo(String url, Instant now) {
        this.logoUrl = url;
        this.updatedAt = now;
    }

    public void attachCoverImage(String url, Instant now) {
        this.coverImageUrl = url;
        this.updatedAt = now;
    }

    public void removeCoverImage(Instant now) {
        this.coverImageUrl = null;
        this.updatedAt = now;
    }

    public boolean isActive() {
        return status == BusinessStatus.ACTIVE;
    }

    public TenantId id() {
        return id;
    }

    public String legalName() {
        return legalName;
    }

    public String displayName() {
        return displayName;
    }

    public PhoneNumber businessPhoneNumber() {
        return businessPhoneNumber;
    }

    public Email businessEmail() {
        return businessEmail;
    }

    public BusinessStatus status() {
        return status;
    }

    public BusinessType businessType() {
        return businessType;
    }

    public @Nullable String certificateDocumentUrl() {
        return certificateDocumentUrl;
    }

    public @Nullable String logoUrl() {
        return logoUrl;
    }

    public @Nullable String coverImageUrl() {
        return coverImageUrl;
    }

    public @Nullable String description() {
        return description;
    }

    public @Nullable UUID ownerStaffAccountId() {
        return ownerStaffAccountId;
    }

    public boolean resubmissionAllowed() {
        return resubmissionAllowed;
    }

    public int resubmissionCount() {
        return resubmissionCount;
    }

    public @Nullable String rejectionReason() {
        return rejectionReason;
    }

    public @Nullable String statusReason() {
        return statusReason;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public @Nullable Instant approvedAt() {
        return approvedAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
