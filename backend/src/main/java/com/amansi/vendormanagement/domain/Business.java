package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Business {

    private final TenantId id;
    private String legalName;
    private String displayName;
    private final PhoneNumber businessPhoneNumber;
    private final Email businessEmail;
    private BusinessStatus status;
    private final BusinessVertical vertical;
    private @Nullable String certificateDocumentUrl;
    private @Nullable UUID ownerStaffAccountId;
    private final Instant createdAt;
    private Instant updatedAt;

    private Business(
            TenantId id, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessStatus status, BusinessVertical vertical,
            @Nullable String certificateDocumentUrl, @Nullable UUID ownerStaffAccountId,
            Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.legalName = legalName;
        this.displayName = displayName;
        this.businessPhoneNumber = businessPhoneNumber;
        this.businessEmail = businessEmail;
        this.status = status;
        this.vertical = vertical;
        this.certificateDocumentUrl = certificateDocumentUrl;
        this.ownerStaffAccountId = ownerStaffAccountId;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Business registerPendingReview(
            String legalName, String displayName, PhoneNumber businessPhoneNumber, Email businessEmail,
            BusinessVertical vertical, Instant now) {
        return new Business(TenantId.generate(), legalName, displayName, businessPhoneNumber, businessEmail,
            BusinessStatus.PENDING_REVIEW, vertical, null, null, now, now);
    }

    public static Business reconstitute(
            TenantId id, String legalName, String displayName, PhoneNumber businessPhoneNumber,
            Email businessEmail, BusinessStatus status, BusinessVertical vertical,
            @Nullable String certificateDocumentUrl, @Nullable UUID ownerStaffAccountId,
            Instant createdAt, Instant updatedAt) {
        return new Business(id, legalName, displayName, businessPhoneNumber, businessEmail, status, vertical,
            certificateDocumentUrl, ownerStaffAccountId, createdAt, updatedAt);
    }

    public void approve(Instant now) {
        if (status != BusinessStatus.PENDING_REVIEW) {
            throw new IllegalStateException("cannot approve a business with status " + status);
        }
        status = BusinessStatus.ACTIVE;
        updatedAt = now;
    }

    public void suspend(Instant now) {
        if (status != BusinessStatus.ACTIVE) {
            throw new IllegalStateException("cannot suspend a business with status " + status);
        }
        status = BusinessStatus.SUSPENDED;
        updatedAt = now;
    }

    public void reactivate(Instant now) {
        if (status != BusinessStatus.SUSPENDED) {
            throw new IllegalStateException("cannot reactivate a business with status " + status);
        }
        status = BusinessStatus.ACTIVE;
        updatedAt = now;
    }

    public void deactivate(Instant now) {
        if (status != BusinessStatus.ACTIVE && status != BusinessStatus.SUSPENDED) {
            throw new IllegalStateException("cannot deactivate a business with status " + status);
        }
        status = BusinessStatus.DEACTIVATED;
        updatedAt = now;
    }

    public void assignOwner(UUID staffAccountId, Instant now) {
        this.ownerStaffAccountId = staffAccountId;
        this.updatedAt = now;
    }

    public void attachCertificate(String url, Instant now) {
        this.certificateDocumentUrl = url;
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

    public BusinessVertical vertical() {
        return vertical;
    }

    public @Nullable String certificateDocumentUrl() {
        return certificateDocumentUrl;
    }

    public @Nullable UUID ownerStaffAccountId() {
        return ownerStaffAccountId;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
