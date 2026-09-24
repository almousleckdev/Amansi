package com.amansi.vendormanagement.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "vendor_staff_account", schema = "vendormanagement")
public class VendorStaffAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id")
    private @Nullable UUID businessId;

    @Column(name = "phone_number", nullable = false)
    private String phoneNumber;

    @Column(name = "password_hash")
    private @Nullable String passwordHash;

    @Column(name = "role", nullable = false)
    private String role;

    @Column(name = "location_scope_type", nullable = false)
    private String locationScopeType;

    @Column(name = "location_scope_ids")
    private @Nullable String locationScopeIds;

    @Column(name = "owner_full_name")
    private @Nullable String ownerFullName;

    @Column(name = "owner_id_document_type")
    private @Nullable String ownerIdDocumentType;

    @Column(name = "owner_id_front_url")
    private @Nullable String ownerIdFrontUrl;

    @Column(name = "owner_id_back_url")
    private @Nullable String ownerIdBackUrl;

    @Column(name = "active", nullable = false)
    private boolean active;

    @Column(name = "must_change_password", nullable = false)
    private boolean mustChangePassword;

    @Column(name = "removed", nullable = false)
    private boolean removed;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected VendorStaffAccountJpaEntity() {
    }

    public VendorStaffAccountJpaEntity(
            UUID id, @Nullable UUID businessId, String phoneNumber, @Nullable String passwordHash, String role,
            String locationScopeType, @Nullable String locationScopeIds, @Nullable String ownerFullName,
            @Nullable String ownerIdDocumentType, @Nullable String ownerIdFrontUrl, @Nullable String ownerIdBackUrl,
            boolean active, boolean mustChangePassword, boolean removed, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.phoneNumber = phoneNumber;
        this.passwordHash = passwordHash;
        this.role = role;
        this.locationScopeType = locationScopeType;
        this.locationScopeIds = locationScopeIds;
        this.ownerFullName = ownerFullName;
        this.ownerIdDocumentType = ownerIdDocumentType;
        this.ownerIdFrontUrl = ownerIdFrontUrl;
        this.ownerIdBackUrl = ownerIdBackUrl;
        this.active = active;
        this.mustChangePassword = mustChangePassword;
        this.removed = removed;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public @Nullable UUID getBusinessId() { return businessId; }
    public String getPhoneNumber() { return phoneNumber; }
    public @Nullable String getPasswordHash() { return passwordHash; }
    public String getRole() { return role; }
    public String getLocationScopeType() { return locationScopeType; }
    public @Nullable String getLocationScopeIds() { return locationScopeIds; }
    public @Nullable String getOwnerFullName() { return ownerFullName; }
    public @Nullable String getOwnerIdDocumentType() { return ownerIdDocumentType; }
    public @Nullable String getOwnerIdFrontUrl() { return ownerIdFrontUrl; }
    public @Nullable String getOwnerIdBackUrl() { return ownerIdBackUrl; }
    public boolean isActive() { return active; }
    public boolean isMustChangePassword() { return mustChangePassword; }
    public boolean isRemoved() { return removed; }
    public Instant getCreatedAt() { return createdAt; }

    public void setBusinessId(@Nullable UUID businessId) { this.businessId = businessId; }
    public void setPasswordHash(@Nullable String passwordHash) { this.passwordHash = passwordHash; }
    public void setRole(String role) { this.role = role; }
    public void setActive(boolean active) { this.active = active; }
    public void setMustChangePassword(boolean mustChangePassword) { this.mustChangePassword = mustChangePassword; }
    public void setRemoved(boolean removed) { this.removed = removed; }

    public void setLocationScope(String locationScopeType, @Nullable String locationScopeIds) {
        this.locationScopeType = locationScopeType;
        this.locationScopeIds = locationScopeIds;
    }

    public void setOwnerIdentity(
            @Nullable String ownerFullName, @Nullable String ownerIdDocumentType,
            @Nullable String ownerIdFrontUrl, @Nullable String ownerIdBackUrl) {
        this.ownerFullName = ownerFullName;
        this.ownerIdDocumentType = ownerIdDocumentType;
        this.ownerIdFrontUrl = ownerIdFrontUrl;
        this.ownerIdBackUrl = ownerIdBackUrl;
    }
}
