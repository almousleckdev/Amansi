package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.AuditLogPage;

import java.util.List;

public record AuditLogPageResponse(List<AuditLogEntryResponse> entries, long total, int page, int size) {

    public static AuditLogPageResponse from(AuditLogPage page, int pageNumber, int size) {
        return new AuditLogPageResponse(
            page.entries().stream().map(AuditLogEntryResponse::from).toList(), page.total(), pageNumber, size);
    }
}
