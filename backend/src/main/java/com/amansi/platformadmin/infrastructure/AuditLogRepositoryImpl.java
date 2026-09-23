package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AuditLogEntry;
import com.amansi.platformadmin.domain.AuditLogRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;

@Repository
class AuditLogRepositoryImpl implements AuditLogRepository {

    private final JdbcTemplate adminJdbcTemplate;

    AuditLogRepositoryImpl(@Qualifier("adminJdbcTemplate") JdbcTemplate adminJdbcTemplate) {
        this.adminJdbcTemplate = adminJdbcTemplate;
    }

    @Override
    public void record(AuditLogEntry entry) {
        adminJdbcTemplate.update(
            """
            insert into platformadmin.audit_log
                (id, actor_id, action, resource_type, resource_id, result, occurred_at, correlation_id,
                 ip_address, user_agent, metadata)
            values (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            entry.id(), entry.actorId(), entry.action(), entry.resourceType(), entry.resourceId(),
            entry.result().name(), Timestamp.from(entry.timestamp()), entry.correlationId(),
            entry.ipAddress(), entry.userAgent(), entry.metadata());
    }
}
