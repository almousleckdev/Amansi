package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record SupportRequestResponse(
    UUID id, String category, @Nullable UUID deliveryId, String message, String status, Instant createdAt,
    @Nullable Instant resolvedAt) {

    static SupportRequestResponse from(DriverSupportRequest request) {
        return new SupportRequestResponse(
            request.id(), request.category().name(), request.deliveryTaskId(), request.message(),
            request.status().name(), request.createdAt(), request.resolvedAt());
    }
}
