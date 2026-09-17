package com.amansi.customeridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class CustomerAccount {

    private final UUID id;
    private @Nullable PhoneNumber phoneNumber;
    private boolean phoneVerified;
    private final @Nullable String googleSubject;
    private final @Nullable String appleSubject;
    private final Instant createdAt;

    private CustomerAccount(UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.createdAt = createdAt;
    }

    public static CustomerAccount registerViaPhone(PhoneNumber phoneNumber) {
        return new CustomerAccount(UUID.randomUUID(), phoneNumber, true, null, null, Instant.now());
    }

    public static CustomerAccount registerViaGoogle(String googleSubject) {
        return new CustomerAccount(UUID.randomUUID(), null, false, googleSubject, null, Instant.now());
    }

    public static CustomerAccount registerViaApple(String appleSubject) {
        return new CustomerAccount(UUID.randomUUID(), null, false, null, appleSubject, Instant.now());
    }

    public static CustomerAccount reconstitute(UUID id, @Nullable PhoneNumber phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, Instant createdAt) {
        return new CustomerAccount(id, phoneNumber, phoneVerified, googleSubject, appleSubject, createdAt);
    }

    public void verifyPhone(PhoneNumber phoneNumber) {
        this.phoneNumber = phoneNumber;
        this.phoneVerified = true;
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

    public Instant createdAt() {
        return createdAt;
    }
}
