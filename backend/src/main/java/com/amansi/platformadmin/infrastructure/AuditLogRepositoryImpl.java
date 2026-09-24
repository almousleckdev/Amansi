package com.amansi.platformadmin.infrastructure;

import com.amansi.platformadmin.domain.AuditLogEntry;
import com.amansi.platformadmin.domain.AuditLogEntryView;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditLogPage;
import com.amansi.platformadmin.domain.AuditLogRepository;
import com.amansi.platformadmin.domain.AuditResult;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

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

    @Override
    public AuditLogPage search(AuditLogFilter filter, int page, int size) {
        var conditions = new ArrayList<String>();
        var arguments = new ArrayList<Object>();
        if (filter.actorId() != null) {
            conditions.add("log.actor_id = ?");
            arguments.add(filter.actorId());
        }
        if (filter.action() != null) {
            conditions.add("log.action = ?");
            arguments.add(filter.action());
        }
        if (filter.resourceType() != null) {
            conditions.add("log.resource_type = ?");
            arguments.add(filter.resourceType());
        }
        if (filter.result() != null) {
            conditions.add("log.result = ?");
            arguments.add(filter.result().name());
        }
        if (filter.from() != null) {
            conditions.add("log.occurred_at >= ?");
            arguments.add(Timestamp.from(filter.from()));
        }
        if (filter.to() != null) {
            conditions.add("log.occurred_at < ?");
            arguments.add(Timestamp.from(filter.to()));
        }
        var where = conditions.isEmpty() ? "" : " where " + String.join(" and ", conditions);

        Long total = adminJdbcTemplate.queryForObject(
            "select count(*) from platformadmin.audit_log log" + where, Long.class, arguments.toArray());

        var pageArguments = new ArrayList<>(arguments);
        pageArguments.add(size);
        pageArguments.add((long) page * size);
        List<AuditLogEntryView> entries = adminJdbcTemplate.query(
            """
            select log.*, admin.username as actor_username
            from platformadmin.audit_log log
            left join platformadmin.admin_user admin on admin.id = log.actor_id
            """ + where + " order by log.occurred_at desc, log.id limit ? offset ?",
            this::mapView, pageArguments.toArray());
        return new AuditLogPage(entries, total == null ? 0 : total);
    }

    private AuditLogEntryView mapView(ResultSet rs, int rowNum) throws SQLException {
        var entry = new AuditLogEntry(
            (UUID) rs.getObject("id"), (UUID) rs.getObject("actor_id"), rs.getString("action"),
            rs.getString("resource_type"), rs.getString("resource_id"), AuditResult.valueOf(rs.getString("result")),
            rs.getTimestamp("occurred_at").toInstant(), rs.getString("correlation_id"), rs.getString("ip_address"),
            rs.getString("user_agent"), rs.getString("metadata"));
        return new AuditLogEntryView(entry, rs.getString("actor_username"));
    }
}
