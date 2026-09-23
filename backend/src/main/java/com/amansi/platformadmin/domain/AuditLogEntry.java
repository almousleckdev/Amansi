package com.amansi.platformadmin.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AuditLogEntry(
    UUID id,
    UUID actorId,
    String action,
    String resourceType,
    @Nullable String resourceId,
    AuditResult result,
    Instant timestamp,
    @Nullable String correlationId,
    @Nullable String ipAddress,
    @Nullable String userAgent,
    @Nullable String metadata) {

    public static AuditLogEntry of(
            UUID actorId, String action, String resourceType, @Nullable String resourceId, AuditResult result,
            Instant now, @Nullable String correlationId, @Nullable String ipAddress, @Nullable String userAgent,
            @Nullable String metadata) {
        return new AuditLogEntry(
            UUID.randomUUID(), actorId, action, resourceType, resourceId, result, now, correlationId,
            ipAddress, userAgent, metadata);
    }
}
