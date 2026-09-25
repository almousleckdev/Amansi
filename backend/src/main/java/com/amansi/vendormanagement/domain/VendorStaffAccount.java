package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class VendorStaffAccount {

    private final UUID id;
    private @Nullable TenantId businessId;
    private final PhoneNumber phoneNumber;
    private @Nullable String passwordHash;
    private VendorStaffRole role;
    private LocationScope locationScope;
    private @Nullable OwnerIdentity ownerIdentity;
    private boolean active;
    private boolean mustChangePassword;
    private boolean removed;
    private final Instant createdAt;

    private VendorStaffAccount(
            UUID id, @Nullable TenantId businessId, PhoneNumber phoneNumber, @Nullable String passwordHash,
            VendorStaffRole role, LocationScope locationScope, @Nullable OwnerIdentity ownerIdentity,
            boolean active, boolean mustChangePassword, boolean removed, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.phoneNumber = phoneNumber;
        this.passwordHash = passwordHash;
        this.role = role;
        this.locationScope = locationScope;
        this.ownerIdentity = ownerIdentity;
        this.active = active;
        this.mustChangePassword = mustChangePassword;
        this.removed = removed;
        this.createdAt = createdAt;
    }

    public static VendorStaffAccount create(TenantId businessId, PhoneNumber phoneNumber, VendorStaffRole role, LocationScope locationScope, Instant now) {
        return new VendorStaffAccount(UUID.randomUUID(), businessId, phoneNumber, null, role, locationScope, null, true, false, false, now);
    }

    public static VendorStaffAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new VendorStaffAccount(
            UUID.randomUUID(), null, phoneNumber, null, VendorStaffRole.OWNER, new AllLocations(), null, true, false, false, now);
    }

    public static VendorStaffAccount reconstitute(
            UUID id, @Nullable TenantId businessId, PhoneNumber phoneNumber, @Nullable String passwordHash,
            VendorStaffRole role, LocationScope locationScope, @Nullable OwnerIdentity ownerIdentity,
            boolean active, boolean mustChangePassword, boolean removed, Instant createdAt) {
        return new VendorStaffAccount(
            id, businessId, phoneNumber, passwordHash, role, locationScope, ownerIdentity, active,
            mustChangePassword, removed, createdAt);
    }

    public void changeRole(VendorStaffRole newRole) {
        if (role == VendorStaffRole.OWNER) {
            throw new InvalidStateTransitionException("ownership must be transferred, not changed via changeRole");
        }
        this.role = newRole;
    }

    public void deactivate() {
        if (role == VendorStaffRole.OWNER) {
            throw new InvalidStateTransitionException("the owner account cannot be deactivated");
        }
        this.active = false;
    }

    public void reactivate() {
        if (removed) {
            throw new InvalidStateTransitionException("a removed account cannot be reactivated");
        }
        this.active = true;
    }

    public void changeLocationScope(LocationScope newScope) {
        this.locationScope = newScope;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
        this.mustChangePassword = false;
    }

    public void assignTemporaryPassword(String passwordHash) {
        this.passwordHash = passwordHash;
        this.mustChangePassword = true;
    }

    public void remove() {
        if (role == VendorStaffRole.OWNER) {
            throw new InvalidStateTransitionException("the owner account cannot be removed");
        }
        this.removed = true;
        this.active = false;
    }

    public void linkToBusiness(TenantId businessId) {
        if (this.businessId != null) {
            throw new IllegalStateException("vendor staff account is already linked to a business");
        }
        this.businessId = businessId;
    }

    public void recordOwnerIdentity(OwnerIdentity ownerIdentity) {
        if (role != VendorStaffRole.OWNER) {
            throw new IllegalStateException("only the OWNER role carries owner identity documents");
        }
        this.ownerIdentity = ownerIdentity;
    }

    public boolean hasPassword() {
        return passwordHash != null;
    }

    public boolean isActive() {
        return active;
    }

    public boolean mustChangePassword() {
        return mustChangePassword;
    }

    public boolean isRemoved() {
        return removed;
    }

    public boolean isLinkedToBusiness() {
        return businessId != null;
    }

    public UUID id() {
        return id;
    }

    public @Nullable TenantId businessId() {
        return businessId;
    }

    public PhoneNumber phoneNumber() {
        return phoneNumber;
    }

    public @Nullable String passwordHash() {
        return passwordHash;
    }

    public VendorStaffRole role() {
        return role;
    }

    public LocationScope locationScope() {
        return locationScope;
    }

    public @Nullable OwnerIdentity ownerIdentity() {
        return ownerIdentity;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
