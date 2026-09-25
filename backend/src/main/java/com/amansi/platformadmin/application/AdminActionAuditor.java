package com.amansi.platformadmin.application;

import com.amansi.platformadmin.domain.AuditResult;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

@NamedInterface
@Service
public class AdminActionAuditor {

    private final AuditLogService auditLogService;

    public AdminActionAuditor(AuditLogService auditLogService) {
        this.auditLogService = auditLogService;
    }

    public void record(String action, String resourceType, String resourceId, @Nullable String detail) {
        var actorId = AdminActorContext.current().map(ResolvedAdminActor::adminId).orElse(null);
        auditLogService.record(actorId, action, resourceType, resourceId, AuditResult.SUCCESS, null, null, detail);
    }
}
