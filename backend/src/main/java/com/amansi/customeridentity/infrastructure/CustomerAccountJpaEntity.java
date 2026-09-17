package com.amansi.customeridentity.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "customer_account", schema = "customeridentity")
public class CustomerAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "phone_number")
    private String phoneNumber;

    @Column(name = "phone_verified", nullable = false)
    private boolean phoneVerified;

    @Column(name = "google_subject")
    private String googleSubject;

    @Column(name = "apple_subject")
    private String appleSubject;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected CustomerAccountJpaEntity() {
    }

    public CustomerAccountJpaEntity(UUID id, String phoneNumber, boolean phoneVerified,
            String googleSubject, String appleSubject, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.phoneVerified = phoneVerified;
        this.googleSubject = googleSubject;
        this.appleSubject = appleSubject;
        this.createdAt = createdAt;
    }

    public UUID getId() {
        return id;
    }

    public String getPhoneNumber() {
        return phoneNumber;
    }

    public boolean isPhoneVerified() {
        return phoneVerified;
    }

    public String getGoogleSubject() {
        return googleSubject;
    }

    public String getAppleSubject() {
        return appleSubject;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }
}
