package com.amansi.driveridentity.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

public class DriverSupportRequest {

    public static final int MAX_MESSAGE_LENGTH = 1000;

    private final UUID id;
    private final UUID driverId;
    private final SupportCategory category;
    private final @Nullable UUID deliveryTaskId;
    private final String message;
    private SupportRequestStatus status;
    private final Instant createdAt;
    private @Nullable Instant resolvedAt;
    private @Nullable UUID resolvedBy;

    private DriverSupportRequest(
            UUID id, UUID driverId, SupportCategory category, @Nullable UUID deliveryTaskId, String message,
            SupportRequestStatus status, Instant createdAt, @Nullable Instant resolvedAt, @Nullable UUID resolvedBy) {
        this.id = id;
        this.driverId = driverId;
        this.category = category;
        this.deliveryTaskId = deliveryTaskId;
        this.message = message;
        this.status = status;
        this.createdAt = createdAt;
        this.resolvedAt = resolvedAt;
        this.resolvedBy = resolvedBy;
    }

    public static DriverSupportRequest open(
            UUID driverId, SupportCategory category, @Nullable UUID deliveryTaskId, String message, Instant now) {
        var trimmed = message.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_MESSAGE_LENGTH) {
            throw new IllegalArgumentException("the message must be 1 to " + MAX_MESSAGE_LENGTH + " characters");
        }
        return new DriverSupportRequest(
            UUID.randomUUID(), driverId, category, deliveryTaskId, trimmed, SupportRequestStatus.OPEN, now, null, null);
    }

    public static DriverSupportRequest reconstitute(
            UUID id, UUID driverId, SupportCategory category, @Nullable UUID deliveryTaskId, String message,
            SupportRequestStatus status, Instant createdAt, @Nullable Instant resolvedAt, @Nullable UUID resolvedBy) {
        return new DriverSupportRequest(
            id, driverId, category, deliveryTaskId, message, status, createdAt, resolvedAt, resolvedBy);
    }

    public void resolve(UUID adminId, Instant now) {
        if (status != SupportRequestStatus.OPEN) {
            throw new ConflictException(
                "this request was already resolved", "SUPPORT_REQUEST_ALREADY_RESOLVED", Map.of());
        }
        status = SupportRequestStatus.RESOLVED;
        resolvedAt = now;
        resolvedBy = adminId;
    }

    public UUID id() {
        return id;
    }

    public UUID driverId() {
        return driverId;
    }

    public SupportCategory category() {
        return category;
    }

    public @Nullable UUID deliveryTaskId() {
        return deliveryTaskId;
    }

    public String message() {
        return message;
    }

    public SupportRequestStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public @Nullable Instant resolvedAt() {
        return resolvedAt;
    }

    public @Nullable UUID resolvedBy() {
        return resolvedBy;
    }
}
