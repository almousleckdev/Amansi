package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class CustomerAccount {

    public static final int MAX_REASON_LENGTH = 1000;

    private final UUID id;
    private @Nullable PhoneNumber phoneNumber;
    private boolean phoneVerified;
    private final @Nullable String googleSubject;
    private final @Nullable String appleSubject;
    private @Nullable String passwordHash;
    private CustomerAccountStatus status;
    private @Nullable String statusReason;
    private @Nullable Instant statusChangedAt;
    private final Instant createdAt;

    private CustomerAccount(
            UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            CustomerAccountStatus status, @Nullable String statusReason, @Nullable Instant statusChangedAt,
            Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.passwordHash = passwordHash;
        this.status = status;
        this.statusReason = statusReason;
        this.statusChangedAt = statusChangedAt;
        this.createdAt = createdAt;
    }

    public static CustomerAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), phoneNumber, true, null, null, null, CustomerAccountStatus.ACTIVE, null, null, now);
    }

    public static CustomerAccount registerViaGoogle(String googleSubject, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), null, false, googleSubject, null, null, CustomerAccountStatus.ACTIVE, null, null, now);
    }

    public static CustomerAccount registerViaApple(String appleSubject, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), null, false, null, appleSubject, null, CustomerAccountStatus.ACTIVE, null, null, now);
    }

    public static CustomerAccount reconstitute(
            UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            CustomerAccountStatus status, @Nullable String statusReason, @Nullable Instant statusChangedAt,
            Instant createdAt) {
        return new CustomerAccount(
            id, phoneNumber, phoneVerified, googleSubject, appleSubject, passwordHash, status, statusReason,
            statusChangedAt, createdAt);
    }

    public void verifyPhone(PhoneNumber phoneNumber) {
        this.phoneNumber = phoneNumber;
        this.phoneVerified = true;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public void block(String reason, Instant now) {
        if (status != CustomerAccountStatus.ACTIVE) {
            throw new InvalidStateTransitionException("cannot block a customer with status " + status);
        }
        changeStatus(CustomerAccountStatus.BLOCKED, requireReason(reason), now);
    }

    public void unblock(Instant now) {
        if (status != CustomerAccountStatus.BLOCKED) {
            throw new InvalidStateTransitionException("cannot unblock a customer with status " + status);
        }
        changeStatus(CustomerAccountStatus.ACTIVE, null, now);
    }

    public void delete(String reason, Instant now) {
        if (status == CustomerAccountStatus.DELETED) {
            throw new InvalidStateTransitionException("the customer is already deleted");
        }
        changeStatus(CustomerAccountStatus.DELETED, requireReason(reason), now);
    }

    private void changeStatus(CustomerAccountStatus newStatus, @Nullable String reason, Instant now) {
        this.status = newStatus;
        this.statusReason = reason;
        this.statusChangedAt = now;
    }

    private static String requireReason(String reason) {
        if (reason == null || reason.isBlank()) {
            throw new IllegalArgumentException("a reason is required");
        }
        var trimmed = reason.trim();
        if (trimmed.length() > MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be at most " + MAX_REASON_LENGTH + " characters");
        }
        return trimmed;
    }

    public boolean isActive() {
        return status == CustomerAccountStatus.ACTIVE;
    }

    public UUID id() {
        return id;
    }

    public @Nullable PhoneNumber phoneNumber() {
        return phoneNumber;
    }

    public boolean phoneVerified() {
        return phoneVerified;
    }

    public @Nullable String googleSubject() {
        return googleSubject;
    }

    public @Nullable String appleSubject() {
        return appleSubject;
    }

    public @Nullable String passwordHash() {
        return passwordHash;
    }

    public List<CustomerSignInMethod> signInMethods() {
        var methods = new ArrayList<CustomerSignInMethod>();
        if (phoneNumber != null && phoneVerified) {
            methods.add(CustomerSignInMethod.PHONE);
        }
        if (googleSubject != null) {
            methods.add(CustomerSignInMethod.GOOGLE);
        }
        if (appleSubject != null) {
            methods.add(CustomerSignInMethod.APPLE);
        }
        return List.copyOf(methods);
    }

    public boolean hasPassword() {
        return passwordHash != null;
    }

    public CustomerAccountStatus status() {
        return status;
    }

    public @Nullable String statusReason() {
        return statusReason;
    }

    public @Nullable Instant statusChangedAt() {
        return statusChangedAt;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
