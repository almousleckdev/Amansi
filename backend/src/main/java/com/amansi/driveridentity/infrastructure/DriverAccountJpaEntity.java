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

    @Column(name = "availability", nullable = false)
    private String availability;

    @Column(name = "password_hash")
    private String passwordHash;

    @Column(name = "status_reason")
    private String statusReason;

    @Column(name = "resubmission_allowed", nullable = false)
    private boolean resubmissionAllowed = true;

    @Column(name = "resubmission_count", nullable = false)
    private int resubmissionCount;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected DriverAccountJpaEntity() {
    }

    public DriverAccountJpaEntity(
            UUID id, String phoneNumber, String status, String availability, String passwordHash, Instant createdAt) {
        this.id = id;
        this.phoneNumber = phoneNumber;
        this.status = status;
        this.availability = availability;
        this.passwordHash = passwordHash;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public String getPhoneNumber() { return phoneNumber; }
    public void setPhoneNumber(String phoneNumber) {
        this.phoneNumber = phoneNumber;
    }

    public String getStatus() { return status; }
    public String getAvailability() { return availability; }
    public String getPasswordHash() { return passwordHash; }
    public String getStatusReason() { return statusReason; }
    public boolean isResubmissionAllowed() { return resubmissionAllowed; }
    public int getResubmissionCount() { return resubmissionCount; }
    public Instant getCreatedAt() { return createdAt; }

    public void setResubmissionAllowed(boolean resubmissionAllowed) { this.resubmissionAllowed = resubmissionAllowed; }
    public void setResubmissionCount(int resubmissionCount) { this.resubmissionCount = resubmissionCount; }
    public void setStatus(String status) { this.status = status; }
    public void setAvailability(String availability) { this.availability = availability; }
    public void setStatusReason(String statusReason) { this.statusReason = statusReason; }
    public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }
}
