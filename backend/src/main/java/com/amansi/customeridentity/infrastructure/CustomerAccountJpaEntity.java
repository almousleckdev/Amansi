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

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "status_reason")
    private @Nullable String statusReason;

    @Column(name = "status_changed_at")
    private @Nullable Instant statusChangedAt;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @Column(name = "name")
    private @Nullable String name;

    @Column(name = "email")
    private @Nullable String email;

    @Column(name = "avatar_url")
    private @Nullable String avatarUrl;

    protected CustomerAccountJpaEntity() {
    }

    public CustomerAccountJpaEntity(UUID id, @Nullable String phoneNumber, boolean phoneVerified,
            @Nullable String googleSubject, @Nullable String appleSubject, @Nullable String passwordHash,
            String status, @Nullable String statusReason, @Nullable Instant statusChangedAt, Instant createdAt,
            @Nullable String name, @Nullable String email, @Nullable String avatarUrl) {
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

    public String getStatus() {
        return status;
    }

    public @Nullable String getStatusReason() {
        return statusReason;
    }

    public @Nullable Instant getStatusChangedAt() {
        return statusChangedAt;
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

    public @Nullable String getName() {
        return name;
    }

    public @Nullable String getEmail() {
        return email;
    }

    public @Nullable String getAvatarUrl() {
        return avatarUrl;
    }
}
