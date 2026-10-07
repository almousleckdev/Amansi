package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.OrderDeliveryService;
import com.amansi.deliverydispatch.domain.AssignmentOutcome;
import com.amansi.deliverydispatch.domain.DeliveryAssignmentRepository;
import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.driveridentity.application.DriverAvailabilityService;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Component;

import java.time.Instant;

@Component
class DeliveryCompletionRecorder {

    private final DeliveryAssignmentRepository assignments;
    private final DriverAvailabilityService availability;
    private final OrderDeliveryService orders;
    private final ApplicationEventPublisher events;

    DeliveryCompletionRecorder(
            DeliveryAssignmentRepository assignments, DriverAvailabilityService availability,
            OrderDeliveryService orders, ApplicationEventPublisher events) {
        this.assignments = assignments;
        this.availability = availability;
        this.orders = orders;
        this.events = events;
    }

    void recordDelivered(DeliveryTask task, Instant now) {
        var driverId = task.driverId();
        assignments.close(task.id(), AssignmentOutcome.DELIVERED, null, now);
        availability.release(driverId);
        orders.markDelivered(task.orderId());
        events.publishEvent(new DeliveryCompleted(task.id(), driverId, task.orderReference(), task.driverEarning(), now));
    }
}
