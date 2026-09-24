package com.amansi.platformadmin.domain;

import org.jspecify.annotations.Nullable;

public record AuditLogEntryView(AuditLogEntry entry, @Nullable String actorUsername) {
}
