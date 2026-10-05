package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.DriverWithdrawal;
import com.amansi.paymentscommission.domain.DriverWithdrawalRepository;
import com.amansi.paymentscommission.domain.WithdrawalStatus;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.application.ResolvedAdminActor;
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
public class AdminWithdrawalService {

    private static final String RESOURCE_TYPE = "DRIVER_WITHDRAWAL";

    private final DriverWithdrawalRepository withdrawals;
    private final AuditLogService auditLog;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public AdminWithdrawalService(
            DriverWithdrawalRepository withdrawals, AuditLogService auditLog, ApplicationEventPublisher events,
            Clock clock) {
        this.withdrawals = withdrawals;
        this.auditLog = auditLog;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.PAYOUT_READ)
    public Page<DriverWithdrawal> list(Set<WithdrawalStatus> statuses, PageRequest pageRequest) {
        return withdrawals.findByStatuses(statuses.isEmpty() ? Set.of(WithdrawalStatus.values()) : statuses, pageRequest);
    }

    @Transactional
    @RequiresPermission(Permission.PAYOUT_MANAGE)
    public DriverWithdrawal markPaid(UUID withdrawalId) {
        var withdrawal = lock(withdrawalId);
        withdrawal.markPaid(currentAdminId(), clock.instant());
        return resolved(withdrawal, "DRIVER_WITHDRAWAL_PAID", null);
    }

    @Transactional
    @RequiresPermission(Permission.PAYOUT_MANAGE)
    public DriverWithdrawal reject(UUID withdrawalId, String reason) {
        var withdrawal = lock(withdrawalId);
        withdrawal.reject(currentAdminId(), reason, clock.instant());
        return resolved(withdrawal, "DRIVER_WITHDRAWAL_REJECTED", withdrawal.rejectReason());
    }

    private DriverWithdrawal resolved(DriverWithdrawal withdrawal, String action, String reason) {
        withdrawals.save(withdrawal);
        auditLog.recordAdminAction(action, RESOURCE_TYPE, withdrawal.id().toString(), withdrawal.driverId().toString());
        events.publishEvent(new WithdrawalResolved(
            withdrawal.id(), withdrawal.driverId(), withdrawal.status(), withdrawal.amount(), reason));
        return withdrawal;
    }

    private DriverWithdrawal lock(UUID withdrawalId) {
        return withdrawals.findByIdForUpdate(withdrawalId)
            .orElseThrow(() -> new ResourceNotFoundException("withdrawal not found"));
    }

    private UUID currentAdminId() {
        return AdminActorContext.current().map(ResolvedAdminActor::adminId)
            .orElseThrow(() -> new IllegalStateException("no admin actor is authenticated for this action"));
    }
}
