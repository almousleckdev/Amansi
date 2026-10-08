package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveryOfferRepository;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import com.amansi.platform.api.ConflictException;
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
public class AdminDeliveryService {

    private static final String RESOURCE_TYPE = "DELIVERY_TASK";

    private final DeliveryTaskRepository tasks;
    private final DeliveryAssignmentRepository assignments;
    private final DriverAvailabilityService availability;
    private final DeliveryOfferRepository offers;
    private final DispatchService dispatch;
    private final AuditLogService auditLog;
    private final DispatchPolicy policy;
    private final DeliveryCompletionRecorder completion;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public AdminDeliveryService(
            DeliveryTaskRepository tasks, DeliveryAssignmentRepository assignments,
            DriverAvailabilityService availability, DeliveryOfferRepository offers, DispatchService dispatch, AuditLogService auditLog,
            DispatchPolicy policy, DeliveryCompletionRecorder completion, ApplicationEventPublisher events, Clock clock) {
        this.tasks = tasks;
        this.assignments = assignments;
        this.availability = availability;
        this.offers = offers;
        this.dispatch = dispatch;
        this.auditLog = auditLog;
        this.policy = policy;
        this.completion = completion;
        this.events = events;
        this.clock = clock;
    }

    public int maxCodeFailures() {
        return policy.maxCodeFailures();
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.DELIVERY_READ)
    public Page<DeliveryTask> list(Set<DeliveryStatus> statuses, PageRequest pageRequest) {
        return tasks.findByStatuses(statuses.isEmpty() ? Set.of(DeliveryStatus.values()) : statuses, pageRequest);
    }

    @Transactional(readOnly = true)
    @RequiresPermission(Permission.DELIVERY_READ)
    public DeliveryTask get(UUID taskId) {
        return tasks.findById(taskId).orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
    }

    @Transactional
    @RequiresPermission(Permission.DELIVERY_MANAGE)
    public DeliveryTask redispatch(UUID taskId) {
        var task = lock(taskId);
        task.redispatch(clock.instant());
        save(task);
        auditLog.recordAdminAction("DELIVERY_REDISPATCH", RESOURCE_TYPE, taskId.toString(), null);
        dispatch.offerTo(task);
        return task;
    }

    @Transactional
    @RequiresPermission(Permission.DELIVERY_MANAGE)
    public DeliveryTask assignManually(UUID taskId, UUID driverId) {
        var task = lock(taskId);
        var now = clock.instant();
        availability.claim(driverId);
        task.assignManually(driverId, now);
        save(task);
        offers.withdrawAll(task.id(), now);
        assignments.open(task.id(), driverId, now);
        events.publishEvent(new DeliveryMilestoneReached(
            task.customerId(), task.orderReference(), DeliveryMilestone.RIDER_ASSIGNED));
        events.publishEvent(new DeliveryAssignedByAdmin(driverId, task.orderReference()));
        auditLog.recordAdminAction("DELIVERY_ASSIGN_MANUALLY", RESOURCE_TYPE, taskId.toString(), driverId.toString());
        return task;
    }

    @Transactional
    @RequiresPermission(Permission.DELIVERY_MANAGE)
    public DeliveryTask unlockDeliveryCode(UUID taskId, String reason) {
        var task = lock(taskId);
        task.unlockDeliveryCode(policy.maxCodeFailures(), clock.instant());
        save(task);
        if (task.driverId() != null) {
            events.publishEvent(new DeliveryCodeUnlocked(task.driverId(), task.orderReference()));
        }
        auditLog.recordAdminAction("DELIVERY_CODE_UNLOCKED", RESOURCE_TYPE, taskId.toString(), reason);
        return task;
    }

    @Transactional
    @RequiresPermission(Permission.DELIVERY_MANAGE)
    public DeliveryTask forceComplete(UUID taskId, String reason) {
        var task = lock(taskId);
        var now = clock.instant();
        task.completeWithoutCode(now);
        save(task);
        completion.recordDelivered(task, now);
        auditLog.recordAdminAction("DELIVERY_FORCE_COMPLETED", RESOURCE_TYPE, taskId.toString(), reason);
        return task;
    }

    private DeliveryTask lock(UUID taskId) {
        return tasks.findByIdForUpdate(taskId).orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
    }

    private void save(DeliveryTask task) {
        if (!tasks.save(task)) {
            throw new ConflictException("the delivery changed while it was being updated, please refresh");
        }
    }
}
