package com.amansi.platformadmin.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record AuditLogFilter(
    @Nullable UUID actorId,
    @Nullable String action,
    @Nullable String resourceType,
    @Nullable AuditResult result,
    @Nullable Instant from,
    @Nullable Instant to) {
}
