package com.amansi.customeridentity.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "customer_account", schema = "customeridentity")
public class CustomerAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "phone_number")
    private @Nullable String phoneNumber;

    @Column(name = "phone_verified", nullable = false)
    private boolean phoneVerified;

    @Column(name = "google_subject")
    private @Nullable String googleSubject;

    @Column(name = "apple_subject")
    private @Nullable String appleSubject;

    @Column(name = "password_hash")
    private @Nullable String passwordHash;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected CustomerAccountJpaEntity() {
    }

    public CustomerAccountJpaEntity(UUID id, @Nullable String phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.passwordHash = passwordHash;
        this.createdAt = createdAt;
    }

    public UUID getId() {
        return id;
    }

    public @Nullable String getPhoneNumber() {
        return phoneNumber;
    }

    public boolean isPhoneVerified() {
        return phoneVerified;
    }

    public @Nullable String getGoogleSubject() {
        return googleSubject;
    }

    public @Nullable String getAppleSubject() {
        return appleSubject;
    }

    public @Nullable String getPasswordHash() {
        return passwordHash;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
