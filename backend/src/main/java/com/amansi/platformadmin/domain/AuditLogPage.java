package com.amansi.platformadmin.domain;

import java.util.List;

public record AuditLogPage(List<AuditLogEntryView> entries, long total) {
}
