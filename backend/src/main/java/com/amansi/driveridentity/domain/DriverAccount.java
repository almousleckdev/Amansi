package com.amansi.driveridentity.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class DriverAccount {

    private final UUID id;
    private PhoneNumber phoneNumber;
    private DriverAccountStatus status;
    private DriverAvailability availability;
    private String passwordHash;
    private @Nullable String statusReason;
    private boolean resubmissionAllowed;
    private int resubmissionCount;
    private final Instant createdAt;

    private DriverAccount(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, DriverAvailability availability,
            String passwordHash, @Nullable String statusReason, boolean resubmissionAllowed, int resubmissionCount,
            Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.availability = availability;
        this.passwordHash = passwordHash;
        this.statusReason = statusReason;
        this.resubmissionAllowed = resubmissionAllowed;
        this.resubmissionCount = resubmissionCount;
        this.createdAt = createdAt;
    }

    public static DriverAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new DriverAccount(UUID.randomUUID(), phoneNumber, DriverAccountStatus.PENDING_APPROVAL, DriverAvailability.OFFLINE, null, null, true, 0, now);
    }

    public static DriverAccount reconstitute(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, DriverAvailability availability,
            String passwordHash, @Nullable String statusReason, boolean resubmissionAllowed, int resubmissionCount,
            Instant createdAt) {
        return new DriverAccount(
            id, phoneNumber, status, availability, passwordHash, statusReason, resubmissionAllowed, resubmissionCount,
            createdAt);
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
        reject(reason, true);
    }

    public void reject(String reason, boolean allowResubmission) {
        var trimmed = requireReason(reason);
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new InvalidStateTransitionException("cannot reject a driver account with status " + status);
        }
        status = DriverAccountStatus.REJECTED;
        statusReason = trimmed;
        resubmissionAllowed = allowResubmission;
    }

    public void resubmit() {
        if (status != DriverAccountStatus.REJECTED) {
            throw new InvalidStateTransitionException("cannot resubmit a driver account with status " + status);
        }
        if (!resubmissionAllowed) {
            throw new DomainException("this application was declined and cannot be resubmitted");
        }
        status = DriverAccountStatus.PENDING_APPROVAL;
        statusReason = null;
        resubmissionCount++;
    }

    public boolean canResubmit() {
        return status == DriverAccountStatus.REJECTED && resubmissionAllowed;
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

    public void eraseOnRequest(String reason) {
        var trimmed = requireReason(reason);
        if (status == DriverAccountStatus.DELETED) {
            throw new InvalidStateTransitionException("the driver account is already deleted");
        }
        status = DriverAccountStatus.DELETED;
        statusReason = trimmed;
        availability = DriverAvailability.OFFLINE;
        passwordHash = null;
        phoneNumber = PhoneNumber.erasedFor(id);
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

    public boolean resubmissionAllowed() {
        return resubmissionAllowed;
    }

    public int resubmissionCount() {
        return resubmissionCount;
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
