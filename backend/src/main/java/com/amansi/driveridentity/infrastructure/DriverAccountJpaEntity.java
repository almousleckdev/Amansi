package com.amansi.driveridentity.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "driver_account", schema = "driveridentity")
public class DriverAccountJpaEntity {

    @Id
    private UUID id;

    @Column(name = "phone_number", nullable = false)
    private String phoneNumber;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "password_hash")
    private String passwordHash;

    @Column(name = "rejection_reason")
    private String rejectionReason;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected DriverAccountJpaEntity() {
    }

    public DriverAccountJpaEntity(UUID id, String phoneNumber, String status, String passwordHash, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.passwordHash = passwordHash;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public String getPhoneNumber() { return phoneNumber; }
    public String getStatus() { return status; }
    public String getPasswordHash() { return passwordHash; }
    public String getRejectionReason() { return rejectionReason; }
    public Instant getCreatedAt() { return createdAt; }

    public void setStatus(String status) { this.status = status; }
    public void setRejectionReason(String rejectionReason) { this.rejectionReason = rejectionReason; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }
}
