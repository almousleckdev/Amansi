package com.amansi.customeridentity.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.InvalidStateTransitionException;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public class CustomerAccount {

    public static final int MAX_REASON_LENGTH = 1000;
    public static final int MAX_NAME_LENGTH = 100;

    private final UUID id;
    private @Nullable PhoneNumber phoneNumber;
    private boolean phoneVerified;
    private @Nullable String googleSubject;
    private @Nullable String appleSubject;
    private @Nullable String passwordHash;
    private CustomerAccountStatus status;
    private @Nullable String statusReason;
    private @Nullable Instant statusChangedAt;
    private final Instant createdAt;
    private @Nullable String name;
    private @Nullable Email email;
    private @Nullable String avatarUrl;

    private CustomerAccount(
            UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            CustomerAccountStatus status, @Nullable String statusReason, @Nullable Instant statusChangedAt,
            Instant createdAt, @Nullable String name, @Nullable Email email, @Nullable String avatarUrl) {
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
        this.name = name;
        this.email = email;
        this.avatarUrl = avatarUrl;
    }

    public static CustomerAccount registerViaPhone(PhoneNumber phoneNumber, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), phoneNumber, true, null, null, null, CustomerAccountStatus.ACTIVE, null, null, now,
            null, null, null);
    }

    public static CustomerAccount registerViaGoogle(String googleSubject, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), null, false, googleSubject, null, null, CustomerAccountStatus.ACTIVE, null, null, now,
            null, null, null);
    }

    public static CustomerAccount registerViaApple(String appleSubject, Instant now) {
        return new CustomerAccount(
            UUID.randomUUID(), null, false, null, appleSubject, null, CustomerAccountStatus.ACTIVE, null, null, now,
            null, null, null);
    }

    public static CustomerAccount reconstitute(
            UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            CustomerAccountStatus status, @Nullable String statusReason, @Nullable Instant statusChangedAt,
            Instant createdAt, @Nullable String name, @Nullable Email email, @Nullable String avatarUrl) {
        return new CustomerAccount(
            id, phoneNumber, phoneVerified, googleSubject, appleSubject, passwordHash, status, statusReason,
            statusChangedAt, createdAt, name, email, avatarUrl);
    }

    public void verifyPhone(PhoneNumber phoneNumber) {
        this.phoneNumber = phoneNumber;
        this.phoneVerified = true;
    }

    public void absorbSocialIdentityOf(CustomerAccount pending) {
        this.googleSubject = combined(googleSubject, pending.googleSubject);
        this.appleSubject = combined(appleSubject, pending.appleSubject);
    }

    private static @Nullable String combined(@Nullable String current, @Nullable String added) {
        if (current != null && added != null && !current.equals(added)) {
            throw new ConflictException(
                "this phone number is already linked to another social account", "SOCIAL_ACCOUNT_ALREADY_LINKED", Map.of());
        }
        return current != null ? current : added;
    }

    public void setPasswordHash(String passwordHash) {
        this.passwordHash = passwordHash;
    }

    public void updateProfile(@Nullable String name, @Nullable Email email) {
        this.name = normalizeName(name);
        this.email = email;
    }

    public void attachAvatar(String avatarUrl) {
        this.avatarUrl = avatarUrl;
    }

    private static @Nullable String normalizeName(@Nullable String name) {
        if (name == null) {
            return null;
        }
        var trimmed = name.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > MAX_NAME_LENGTH) {
            throw new IllegalArgumentException("name must be at most " + MAX_NAME_LENGTH + " characters");
        }
        return trimmed;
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

    public void erase(String reason, Instant now) {
        delete(reason, now);
        this.phoneNumber = null;
        this.phoneVerified = false;
        this.googleSubject = null;
        this.appleSubject = null;
        this.passwordHash = null;
        this.name = null;
        this.email = null;
        this.avatarUrl = null;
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

    public @Nullable String name() {
        return name;
    }

    public @Nullable Email email() {
        return email;
    }

    public @Nullable String avatarUrl() {
        return avatarUrl;
    }
}
