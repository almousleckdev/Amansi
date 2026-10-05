package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AdminSupportRequestResponse(
    UUID id, UUID driverId, String category, @Nullable UUID deliveryId, String message, String status,
    Instant createdAt, @Nullable Instant resolvedAt, @Nullable UUID resolvedBy) {

    static AdminSupportRequestResponse from(DriverSupportRequest request) {
        return new AdminSupportRequestResponse(
            request.id(), request.driverId(), request.category().name(), request.deliveryTaskId(), request.message(),
            request.status().name(), request.createdAt(), request.resolvedAt(), request.resolvedBy());
    }
}
