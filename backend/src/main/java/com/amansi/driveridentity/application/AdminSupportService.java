package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverSupportRequest;
import com.amansi.driveridentity.domain.DriverSupportRequestRepository;
import com.amansi.driveridentity.domain.SupportRequestStatus;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Set;
import java.util.UUID;

@Service
public class AdminSupportService {

    private final DriverSupportRequestRepository requests;
    private final AuditLogService auditLog;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public AdminSupportService(
            DriverSupportRequestRepository requests, AuditLogService auditLog, ApplicationEventPublisher events, Clock clock) {
        this.requests = requests;
        this.auditLog = auditLog;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.SUPPORT_READ)
    public Page<DriverSupportRequest> list(Set<SupportRequestStatus> statuses, PageRequest pageRequest) {
        return requests.findByStatuses(
            statuses.isEmpty() ? Set.of(SupportRequestStatus.values()) : statuses, pageRequest);
    }

    @Transactional
    @RequiresPermission(Permission.SUPPORT_MANAGE)
    public DriverSupportRequest resolve(UUID requestId) {
        var request = requests.findByIdForUpdate(requestId)
            .orElseThrow(() -> new ResourceNotFoundException("support request not found"));
        request.resolve(auditLog.currentAdminId(), clock.instant());
        requests.save(request);
        auditLog.recordAdminAction(
            "DRIVER_SUPPORT_RESOLVED", "DRIVER_SUPPORT_REQUEST", requestId.toString(), request.driverId().toString());
        events.publishEvent(new DriverSupportRequestResolved(request.driverId(), requestId));
        return request;
    }
}
