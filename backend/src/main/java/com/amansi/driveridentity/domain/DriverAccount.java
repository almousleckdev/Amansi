package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class DriverAccount {

    private final UUID id;
    private final PhoneNumber phoneNumber;
    private DriverAccountStatus status;
    private String passwordHash;
    private @Nullable String rejectionReason;
    private final Instant createdAt;

    private DriverAccount(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, String passwordHash,
            @Nullable String rejectionReason, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.passwordHash = passwordHash;
        this.rejectionReason = rejectionReason;
        this.createdAt = createdAt;
    }

    public static DriverAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new DriverAccount(UUID.randomUUID(), phoneNumber, DriverAccountStatus.PENDING_APPROVAL, null, null, now);
    }

    public static DriverAccount reconstitute(
            UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, String passwordHash,
            @Nullable String rejectionReason, Instant createdAt) {
        return new DriverAccount(id, phoneNumber, status, passwordHash, rejectionReason, createdAt);
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public void approve() {
        if (status != DriverAccountStatus.PENDING_APPROVAL && status != DriverAccountStatus.SUSPENDED) {
            throw new IllegalStateException("cannot approve a driver account with status " + status);
        }
        status = DriverAccountStatus.APPROVED;
    }

    public void suspend() {
        if (status != DriverAccountStatus.APPROVED) {
            throw new IllegalStateException("cannot suspend a driver account with status " + status);
        }
        status = DriverAccountStatus.SUSPENDED;
    }

    public void reject(String reason) {
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("a rejection reason is required");
        }
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new IllegalStateException("cannot reject a driver account with status " + status);
        }
        status = DriverAccountStatus.REJECTED;
        rejectionReason = reason.trim();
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

    public @Nullable String rejectionReason() {
        return rejectionReason;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public String passwordHash() {
        return passwordHash;
    }
}
