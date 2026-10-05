package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class DriverAccount {

    private final UUID id;
    private final PhoneNumber phoneNumber;
    private DriverAccountStatus status;
    private DriverAvailability availability;
    private String passwordHash;
    private @Nullable String statusReason;
    private final Instant createdAt;

    private DriverAccount(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, DriverAvailability availability,
            String passwordHash, @Nullable String statusReason, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.availability = availability;
        this.passwordHash = passwordHash;
        this.statusReason = statusReason;
        this.createdAt = createdAt;
    }

    public static DriverAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new DriverAccount(UUID.randomUUID(), phoneNumber, DriverAccountStatus.PENDING_APPROVAL, DriverAvailability.OFFLINE, null, null, now);
    }

    public static DriverAccount reconstitute(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, DriverAvailability availability,
            String passwordHash, @Nullable String statusReason, Instant createdAt) {
        return new DriverAccount(id, phoneNumber, status, availability, passwordHash, statusReason, createdAt);
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public void approve() {
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new InvalidStateTransitionException("cannot approve a driver account with status " + status);
        }
        status = DriverAccountStatus.APPROVED;
        statusReason = null;
    }

    public void reactivate() {
        if (status != DriverAccountStatus.SUSPENDED) {
            throw new InvalidStateTransitionException("cannot reactivate a driver account with status " + status);
        }
        status = DriverAccountStatus.APPROVED;
        statusReason = null;
    }

    public void reject(String reason) {
        var trimmed = requireReason(reason);
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new InvalidStateTransitionException("cannot reject a driver account with status " + status);
        }
        status = DriverAccountStatus.REJECTED;
        statusReason = trimmed;
    }

    public void suspend(String reason) {
        var trimmed = requireReason(reason);
        if (status != DriverAccountStatus.APPROVED) {
            throw new InvalidStateTransitionException("cannot suspend a driver account with status " + status);
        }
        status = DriverAccountStatus.SUSPENDED;
        statusReason = trimmed;
        leaveWorkUnlessOnDelivery();
    }

    public void deactivate(String reason) {
        var trimmed = requireReason(reason);
        if (status != DriverAccountStatus.APPROVED && status != DriverAccountStatus.SUSPENDED) {
            throw new InvalidStateTransitionException("cannot deactivate a driver account with status " + status);
        }
        status = DriverAccountStatus.DEACTIVATED;
        statusReason = trimmed;
        leaveWorkUnlessOnDelivery();
    }

    public void delete(String reason) {
        var trimmed = requireReason(reason);
        if (status == DriverAccountStatus.PENDING_APPROVAL || status == DriverAccountStatus.DELETED) {
            throw new InvalidStateTransitionException("cannot delete a driver account with status " + status);
        }
        status = DriverAccountStatus.DELETED;
        statusReason = trimmed;
        leaveWorkUnlessOnDelivery();
    }

    public void goOnline() {
        if (status != DriverAccountStatus.APPROVED) {
            throw new InvalidStateTransitionException("only an approved driver can go online");
        }
        if (availability == DriverAvailability.ON_DELIVERY) {
            throw new InvalidStateTransitionException("a driver on a delivery is already online");
        }
        availability = DriverAvailability.ONLINE_AVAILABLE;
    }

    public void goOffline() {
        if (availability == DriverAvailability.ON_DELIVERY) {
            throw new InvalidStateTransitionException("a driver cannot go offline during a delivery");
        }
        availability = DriverAvailability.OFFLINE;
    }

    public void claimForDelivery() {
        if (status != DriverAccountStatus.APPROVED || availability != DriverAvailability.ONLINE_AVAILABLE) {
            throw new InvalidStateTransitionException("the driver is not available for a delivery");
        }
        availability = DriverAvailability.ON_DELIVERY;
    }

    public void releaseFromDelivery() {
        if (availability != DriverAvailability.ON_DELIVERY) {
            throw new InvalidStateTransitionException("the driver is not on a delivery");
        }
        availability = status == DriverAccountStatus.APPROVED
            ? DriverAvailability.ONLINE_AVAILABLE
            : DriverAvailability.OFFLINE;
    }

    public boolean isAvailableForDelivery() {
        return status == DriverAccountStatus.APPROVED && availability == DriverAvailability.ONLINE_AVAILABLE;
    }

    private void leaveWorkUnlessOnDelivery() {
        if (availability != DriverAvailability.ON_DELIVERY) {
            availability = DriverAvailability.OFFLINE;
        }
    }

    public boolean isRemoved() {
        return status == DriverAccountStatus.DELETED;
    }

    private static String requireReason(String reason) {
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("a reason is required");
        }
        return reason.trim();
    }

    public UUID id() {
        return id;
    }

    public PhoneNumber phoneNumber() {
        return phoneNumber;
    }

    public DriverAccountStatus status() {
        return status;
    }

    public DriverAvailability availability() {
        return availability;
    }

    public @Nullable String statusReason() {
        return statusReason;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public String passwordHash() {
        return passwordHash;
    }
}
