package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.AuditResult;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class AdminActionAuditor {

    private final AuditLogService auditLogService;

    public AdminActionAuditor(AuditLogService auditLogService) {
        this.auditLogService = auditLogService;
    }

    public static final UUID SYSTEM_ACTOR_ID = new UUID(0L, 0L);

    public Optional<UUID> currentAdminId() {
        return AdminActorContext.current().map(ResolvedAdminActor::adminId);
    }

    public UUID requireAdminId() {
        return currentAdminId().orElseThrow(() -> new IllegalStateException("no admin is signed in"));
    }

    public void recordSystem(String action, String resourceType, String resourceId, @Nullable String detail) {
        auditLogService.record(SYSTEM_ACTOR_ID, action, resourceType, resourceId, AuditResult.SUCCESS, null, null, detail);
    }

    public void record(String action, String resourceType, String resourceId, @Nullable String detail) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, resourceType, resourceId, AuditResult.SUCCESS, null, null, detail);
    }
}
