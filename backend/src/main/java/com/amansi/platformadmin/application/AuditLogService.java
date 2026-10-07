package com.amansi.platformadmin.application;

import com.amansi.platform.correlation.CorrelationContext;
import com.amansi.platformadmin.domain.AuditLogEntry;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.AuditLogPage;
import com.amansi.platformadmin.domain.AuditLogRepository;
import com.amansi.platformadmin.domain.AuditResult;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@NamedInterface
@Service
public class AuditLogService {

    private static final int MAX_PAGE_SIZE = 100;

    private final AuditLogRepository repository;
    private final Clock clock;

    public AuditLogService(AuditLogRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    @RequiresPermission(Permission.AUDIT_LOG_READ)
    public AuditLogPage search(AuditLogFilter filter, int page, int size) {
        return repository.search(filter, Math.max(page, 0), Math.min(Math.max(size, 1), MAX_PAGE_SIZE));
    }

    public UUID currentAdminId() {
        return AdminActorContext.current().map(ResolvedAdminActor::adminId)
            .orElseThrow(() -> new IllegalStateException("no admin actor is authenticated for this action"));
    }

    public void recordAdminAction(String action, String resourceType, String resourceId, @Nullable String metadata) {
        record(currentAdminId(), action, resourceType, resourceId, AuditResult.SUCCESS, null, null, metadata);
    }

    public void record(UUID actorId, String action, String resourceType, @Nullable String resourceId, AuditResult result,
            @Nullable String ipAddress, @Nullable String userAgent, @Nullable String metadata) {
        var entry = AuditLogEntry.of(
            actorId, action, resourceType, resourceId, result, clock.instant(),
            CorrelationContext.current().orElse(null), ipAddress, userAgent, metadata);
        repository.record(entry);
    }
}
