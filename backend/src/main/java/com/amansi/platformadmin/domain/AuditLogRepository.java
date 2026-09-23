package com.amansi.platformadmin.domain;

public interface AuditLogRepository {
    void record(AuditLogEntry entry);
}
