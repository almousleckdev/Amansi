package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class DeliveryDriverQuery {

    private final DeliveryTaskRepository tasks;

    public DeliveryDriverQuery(DeliveryTaskRepository tasks) {
        this.tasks = tasks;
    }

    @Transactional(readOnly = true)
    public Optional<UUID> driverOfDeliveredOrder(UUID orderId) {
        return tasks.findByOrderId(orderId).map(DeliveryTask::driverId);
    }
}
