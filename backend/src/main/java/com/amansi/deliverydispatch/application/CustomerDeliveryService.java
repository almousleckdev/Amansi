package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.api.ResourceNotFoundException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class CustomerDeliveryService {

    private final DeliveryTaskRepository tasks;
    private final DriverLocationStore locations;
    private final DriverCardQueryService drivers;

    public CustomerDeliveryService(
            DeliveryTaskRepository tasks, DriverLocationStore locations, DriverCardQueryService drivers) {
        this.tasks = tasks;
        this.locations = locations;
        this.drivers = drivers;
    }

    @Transactional(readOnly = true)
    public CustomerDeliveryView trackingOf(UUID customerId, UUID orderId) {
        var task = tasks.findByOrderId(orderId)
            .filter(found -> found.customerId().equals(customerId))
            .orElseThrow(() -> new ResourceNotFoundException("delivery not found"));
        var driverId = task.driverId();
        if (driverId == null || !task.status().isInProgress()) {
            return new CustomerDeliveryView(task, null, null, null);
        }
        var showCode = task.status() != DeliveryStatus.UNASSIGNED;
        return new CustomerDeliveryView(
            task, showCode ? task.deliveryCode() : null, drivers.find(driverId).orElse(null),
            locations.positionOf(driverId).orElse(null));
    }
}
