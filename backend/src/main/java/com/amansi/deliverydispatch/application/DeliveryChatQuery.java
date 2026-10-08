package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@NamedInterface
@Service
public class DeliveryChatQuery {

    private static final Set<DeliveryStatus> WITH_A_RIDER = Set.of(
        DeliveryStatus.ASSIGNED, DeliveryStatus.EN_ROUTE_TO_VENDOR, DeliveryStatus.ARRIVED_AT_VENDOR,
        DeliveryStatus.PICKED_UP, DeliveryStatus.EN_ROUTE_TO_CUSTOMER, DeliveryStatus.ARRIVED_AT_CUSTOMER);

    private final DeliveryTaskRepository tasks;

    public DeliveryChatQuery(DeliveryTaskRepository tasks) {
        this.tasks = tasks;
    }

    @Transactional(readOnly = true)
    public Optional<UUID> assignedRiderOf(UUID orderId) {
        return tasks.findByOrderId(orderId)
            .filter(task -> WITH_A_RIDER.contains(task.status()))
            .map(DeliveryTask::driverId);
    }

    @Transactional(readOnly = true)
    public boolean hasBeenPickedUp(UUID orderId) {
        return tasks.findByOrderId(orderId)
            .filter(task -> WITH_A_RIDER.contains(task.status()))
            .map(task -> task.status().hasBeenPickedUp())
            .orElse(false);
    }

    @Transactional(readOnly = true)
    public Optional<UUID> activeOrderOf(UUID riderId) {
        return tasks.findInProgressByDriver(riderId).map(DeliveryTask::orderId);
    }
}
