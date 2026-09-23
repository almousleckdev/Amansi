package com.amansi.platformadmin.application;

import com.amansi.platform.correlation.CorrelationContext;
import com.amansi.platformadmin.domain.AuditLogEntry;
import com.amansi.platformadmin.domain.AuditLogRepository;
import com.amansi.platformadmin.domain.AuditResult;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.UUID;

@Service
public class AuditLogService {

    private final AuditLogRepository repository;
    private final Clock clock;

    public AuditLogService(AuditLogRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    public void record(UUID actorId, String action, String resourceType, @Nullable String resourceId, AuditResult result,
            @Nullable String ipAddress, @Nullable String userAgent, @Nullable String metadata) {
        var entry = AuditLogEntry.of(
            actorId, action, resourceType, resourceId, result, clock.instant(),
            CorrelationContext.current().orElse(null), ipAddress, userAgent, metadata);
        repository.record(entry);
    }
}
