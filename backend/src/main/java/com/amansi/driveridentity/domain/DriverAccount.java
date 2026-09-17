package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.time.Instant;
import java.util.UUID;

public class DriverAccount {

    private final UUID id;
    private final PhoneNumber phoneNumber;
    private DriverAccountStatus status;
    private final Instant createdAt;

    private DriverAccount(UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.createdAt = createdAt;
    }

    public static DriverAccount registerViaPhone(PhoneNumber phoneNumber) {
        return new DriverAccount(UUID.randomUUID(), phoneNumber, DriverAccountStatus.PENDING_APPROVAL, Instant.now());
    }

    public static DriverAccount reconstitute(UUID id, PhoneNumber phoneNumber, DriverAccountStatus status, Instant createdAt) {
        return new DriverAccount(id, phoneNumber, status, createdAt);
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

    public void reject() {
        if (status != DriverAccountStatus.PENDING_APPROVAL) {
            throw new IllegalStateException("cannot reject a driver account with status " + status);
        }
        status = DriverAccountStatus.REJECTED;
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

    public Instant createdAt() {
        return createdAt;
    }
}
