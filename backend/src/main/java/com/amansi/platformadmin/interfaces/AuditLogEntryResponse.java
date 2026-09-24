package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.AuditLogEntryView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AuditLogEntryResponse(
    UUID id, UUID actorId, @Nullable String actorUsername, String action, String resourceType,
    @Nullable String resourceId, String result, Instant occurredAt, @Nullable String correlationId) {

    public static AuditLogEntryResponse from(AuditLogEntryView view) {
        var entry = view.entry();
        return new AuditLogEntryResponse(
            entry.id(), entry.actorId(), view.actorUsername(), entry.action(), entry.resourceType(),
            entry.resourceId(), entry.result().name(), entry.timestamp(), entry.correlationId());
    }
}
