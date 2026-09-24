package com.amansi.platformadmin.domain;

public interface AuditLogRepository {
    void record(AuditLogEntry entry);
    AuditLogPage search(AuditLogFilter filter, int page, int size);
}
